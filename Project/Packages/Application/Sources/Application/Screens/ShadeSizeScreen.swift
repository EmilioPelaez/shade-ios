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

	@AppStorage(UserDefaults.Key.IsNow) private var isNow = true
	@AppStorage(UserDefaults.Key.IsHere) private var isHere = true
	@AppStorage(UserDefaults.Key.PickedDate) private var pickedDateInterval = Date.now.timeIntervalSince1970
	@AppStorage(UserDefaults.Key.PickedLatitude) private var pickedLatitude: Double?
	@AppStorage(UserDefaults.Key.PickedLongitude) private var pickedLongitude: Double?

	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@State private var showLocationPicker = false
	@Environment(\.location) var location
	@Environment(\.requestLocation) var requestLocation
	@Environment(\.weather) var weather
	@Environment(\.enableWeather) private var enableWeather
	@Environment(\.disableWeather) private var disableWeather

	public init() {}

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

	var pickedDateBinding: Binding<Date> {
		Binding(get: { pickedDate }, set: { pickedDate = $0 })
	}

	func solarPosition(at date: Date, coordinate: CLLocationCoordinate2D) -> SolarPosition {
		ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)
	}

	public var body: some View {
		Group {
			if let coordinate {
				TimelineView(.periodic(from: .now, by: 1)) { context in
					content(for: isNow ? context.date : pickedDate, coordinate: coordinate)
				}
			} else {
				missingLocationContent
			}
		}
		.onChange(of: isWeatherRelevant, initial: true) { _, isRelevant in
			if isRelevant {
				enableWeather()
			} else {
				disableWeather()
			}
		}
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
		let luminance = skyLuminance(top: position, bottom: aheadPosition, cloudCover: cloudCover)
		let isSkyDark = SunIntensity.isDark(forLuminance: luminance)
		let contrastingColor = SunIntensity.contrastingColor(forLuminance: luminance)
		
		return ZStack {
			TimeOfDayBackground(
				top: position,
				bottom: aheadPosition,
				cloudCover: cloudCover
			)
			.ignoresSafeArea()
			.animation(.easeInOut(duration: 0.3), value: position)
			.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)

			InteractiveShadeSizeView(solarPosition: position, cloudCover: cloudCover)
		}
		.overlay(alignment: .topLeading) {
			WeatherIndicatorView(
				cloudCover: cloudCover,
				temperature: conditions?.temperature,
				markURL: isSkyDark
					? conditions?.attribution?.darkMarkURL
					: conditions?.attribution?.lightMarkURL,
				legalPageURL: conditions?.attribution?.legalPageURL,
				tint: contrastingColor
			)
			.paddingLarge()
			.paddingMedium(.horizontal)
		}
		.overlay(alignment: .topTrailing) {
			NorthIndicatorView()
				.paddingLarge()
				.paddingMedium(.horizontal)
				.allowsHitTesting(false)
		}
		.safeAreaInset(edge: .bottom) {
			controls(for: date)
		}
		.preference(key: ContrastingColorPreferenceKey.self, value: contrastingColor)
	}

	func skyLuminance(top: SolarPosition, bottom: SolarPosition, cloudCover: Double) -> Double {
		[top, bottom]
			.map { SunIntensity.luminance(forElevation: $0.elevation, cloudCover: cloudCover) }
			.reduce(0, +) / 2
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
			stopTrackingNow(from: date)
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
			stopTrackingNow(from: date)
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

	private func useCurrentLocation() {
		isHere = true
		requestLocation()
	}

	private func presentLocationPicker() {
		showLocationPicker = true
	}

	private func stopTrackingNow(from date: Date) {
		guard isNow else { return }
		pickedDate = date
		isNow = false
	}

}

#Preview {
	ShadeSizeScreen()
		.environment(\.location, CLLocation(latitude: 51.5074, longitude: -0.1278))
}

#Preview("No location") {
	ShadeSizeScreen()
}
