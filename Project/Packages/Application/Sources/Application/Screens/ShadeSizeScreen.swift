import SwiftUI
import Logic
import Models
import ShadeViews
import Middleware
import Location
import Weather
import CoreLocation
import UIToolKit

public struct ShadeSizeScreen: View {
	static let gradientInterval: TimeInterval = 30 * 60
	static let weatherAnimationDuration: TimeInterval = 1.5
	static let headingAnimationDuration: TimeInterval = 0.25

	@AppStorage(UserDefaults.Key.IsNow) private var isNow = true
	@AppStorage(UserDefaults.Key.IsHere) private var isHere = true
	@AppStorage(UserDefaults.Key.PickedDate) private var pickedDateInterval = Date.now.timeIntervalSince1970
	@AppStorage(UserDefaults.Key.PickedLatitude) private var pickedLatitude: Double?
	@AppStorage(UserDefaults.Key.PickedLongitude) private var pickedLongitude: Double?
	@AppStorage(UserDefaults.Key.CompassEnabled) private var isCompassEnabled = false

	/// Published by the sky, which is the only thing that knows how bright the
	/// background under the chrome is.
	@State private var contrastingScheme: ColorScheme = .light
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@State private var showLocationPicker = false
	@State private var userRotation: Angle
	/// The compass reading, unwrapped so that crossing north doesn't send the
	/// scene the long way round.
	@State private var trackedHeading: Angle?
	@Environment(\.location) var location
	@Environment(\.requestLocation) var requestLocation
	@Environment(\.weather) var weather
	@Environment(\.enableWeather) private var enableWeather
	@Environment(\.disableWeather) private var disableWeather
	@Environment(\.heading) private var heading
	@Environment(\.enableHeading) private var enableHeading
	@Environment(\.disableHeading) private var disableHeading

	public init() {
		let stored = UserDefaults.standard.double(forKey: UserDefaults.Key.RotationDegrees)

		_userRotation = State(initialValue: Angle.degrees(stored).wrappedToHalfTurn)
	}

	var rotation: SceneRotation {
		SceneRotation(userRotation: userRotation, heading: isCompassEnabled ? trackedHeading : nil)
	}

	var coordinate: CLLocationCoordinate2D? {
		guard isHere else { return pickedCoordinate }
		return location?.coordinate
	}

	var isWeatherRelevant: Bool {
		isNow && isHere
	}

	var pickedDate: Date {
		get { Date(timeIntervalSince1970: pickedDateInterval) }
		nonmutating set { pickedDateInterval = newValue.timeIntervalSince1970 }
	}

	var pickedCoordinate: CLLocationCoordinate2D? {
		get {
			guard let pickedLatitude, let pickedLongitude else { return nil }
			return CLLocationCoordinate2D(latitude: pickedLatitude, longitude: pickedLongitude)
		}
		nonmutating set {
			pickedLatitude = newValue?.latitude
			pickedLongitude = newValue?.longitude
		}
	}

	/// Opening a picker seeds `pickedDate`, so tracking stops only once the value
	/// actually moves. The pickers report their starting value on appear, which
	/// would otherwise cancel "Now" just for looking.
	var pickedDateBinding: Binding<Date> {
		Binding(get: { pickedDate }, set: { newValue in
			guard newValue != pickedDate else { return }
			pickedDate = newValue
			isNow = false
		})
	}

	func solarPosition(at date: Date, coordinate: CLLocationCoordinate2D) -> SolarPosition {
		ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)
	}

	public var body: some View {
		Group {
			if let coordinate {
				TimelineView(.everyMinute) { _ in
					content(for: isNow ? .now : pickedDate, coordinate: coordinate)
				}
			} else {
				missingLocationContent
			}
		}
		.onContrastingSchemeChange { contrastingScheme = $0 }
		.onChange(of: isWeatherRelevant, initial: true) { _, isRelevant in
			if isRelevant {
				enableWeather()
			} else {
				disableWeather()
			}
		}
		.onChange(of: isCompassEnabled, initial: true) { _, isEnabled in
			if isEnabled {
				enableHeading()
			} else {
				disableHeading()
			}
		}
		.onChange(of: heading, initial: true, track(_:_:))
		.sheet(isPresented: $showLocationPicker) {
			locationPickerSheet
		}
	}

	var locationPickerSheet: some View {
		LocationPickerScreen(coordinate: coordinate) { result in
			switch result {
			case .currentLocation:
				useCurrentLocation()
			case let .coordinates(coordinate):
				pickedCoordinate = coordinate
				isHere = false
			}
			showLocationPicker = false
		}
	}

	var missingLocationContent: some View {
		MissingLocationView(
			useCurrentLocation: useCurrentLocation,
			selectLocation: presentLocationPicker
		)
		.frame(maxWidth: .infinity, maxHeight: .infinity)
	}

	func content(for date: Date, coordinate: CLLocationCoordinate2D) -> some View {
		let position = solarPosition(at: date, coordinate: coordinate)
		let aheadPosition = solarPosition(at: date + Self.gradientInterval, coordinate: coordinate)
		let conditions = isWeatherRelevant ? weather : nil
		let cloudCover = conditions?.cloudCover ?? 0

		return ZStack {
			TimeOfDayBackground(
				top: position,
				bottom: aheadPosition,
				cloudCover: cloudCover
			)
			.ignoresSafeArea()
			.animation(.easeInOut(duration: 0.3), value: position)
			.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)

			InteractiveShadeSizeView(
				solarPosition: position,
				cloudCover: cloudCover,
				heading: rotation.heading,
				userRotation: $userRotation
			)
			.ignoresSafeArea()
		}
		.overlay(alignment: .topLeading) {
			WeatherIndicatorView(conditions: conditions)
				.paddingLarge()
			.paddingMedium(.horizontal)
			.environment(\.colorScheme, contrastingScheme)
		}
		.overlay(alignment: .topTrailing) {
			compassButton
				.paddingLarge()
				.paddingMedium(.horizontal)
				.environment(\.colorScheme, contrastingScheme)
		}
		.safeAreaInset(edge: .bottom) {
			controls(for: date)
				.environment(\.colorScheme, contrastingScheme)
		}
	}

	func controls(for date: Date) -> some View {
		GlassEffectContainer(spacing: .paddingMedium) {
			VStack(alignment: .leading, spacing: .paddingMedium) {
				HStack(spacing: .paddingMedium) {
					hereButton
					locationPickerButton
				}
				HStack(spacing: .paddingMedium) {
					nowButton
					datePickerButton(for: date)
					timePickerButton(for: date)
				}
			}
			.frame(maxWidth: .infinity, alignment: .leading)
		}
		.paddingLarge(.horizontal)
		.paddingMedium(.vertical)
	}

	var compassButton: some View {
		Button {
			isCompassEnabled.toggle()
		} label: {
			NorthIndicatorView()
				.squarize()
				.contentShape(Rectangle())
				.rotationEffect(rotation.sceneAngle)
		}
		.buttonStyle(.plain)
		.accessibilityHint(isCompassEnabled ? "Stops following the compass" : "Turns with the compass")
	}

	var nowButton: some View {
		Button {
			isNow = true
		} label: {
			Label("Now", systemImage: "arrow.down")
		}
		.buttonStyle(.control(selected: isNow))
	}

	var hereButton: some View {
		Button(action: useCurrentLocation) {
			Label("Here", systemImage: "location.fill")
		}
		.buttonStyle(.control(selected: isHere))
	}

	var locationPickerButton: some View {
		Button(action: presentLocationPicker) {
			Label(isHere ? "Select Location" : "Selected Location", systemImage: "mappin")
		}
		.buttonStyle(.control(selected: !isHere))
	}

	func datePickerButton(for date: Date) -> some View {
		Button {
			pickedDate = date
			showDatePicker = true
		} label: {
			Label(date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
		}
		.buttonStyle(.control())
		.popover(isPresented: $showDatePicker) {
			DatePicker("Date", selection: pickedDateBinding, displayedComponents: [.date])
				.datePickerStyle(.graphical)
				.labelsHidden()
				.frame(width: 320)
				.padding()
				.presentationCompactAdaptation(.popover)
		}
	}

	func timePickerButton(for date: Date) -> some View {
		Button {
			pickedDate = date
			showTimePicker = true
		} label: {
			Label(date.formatted(date: .omitted, time: .shortened), systemImage: "clock")
		}
		.buttonStyle(.control())
		.popover(isPresented: $showTimePicker) {
			DatePicker("Time", selection: pickedDateBinding, displayedComponents: [.hourAndMinute])
				.datePickerStyle(.wheel)
				.labelsHidden()
				.frame(width: 240)
				.padding()
				.presentationCompactAdaptation(.popover)
		}
	}

	private func track(_: Angle?, _ newHeading: Angle?) {
		guard let newHeading else {
			trackedHeading = nil
			return
		}
		guard let trackedHeading else {
			withAnimation(.easeOut(duration: Self.headingAnimationDuration)) {
				self.trackedHeading = newHeading.wrappedToHalfTurn
			}
			return
		}

		withAnimation(.easeOut(duration: Self.headingAnimationDuration)) {
			self.trackedHeading = newHeading.continuing(from: trackedHeading)
		}
	}

	private func useCurrentLocation() {
		isHere = true
		requestLocation()
	}

	private func presentLocationPicker() {
		showLocationPicker = true
	}

}

#Preview {
	ShadeSizeScreen()
		.environment(\.location, CLLocation(latitude: 51.5074, longitude: -0.1278))
}

#Preview("No location") {
	ShadeSizeScreen()
}
