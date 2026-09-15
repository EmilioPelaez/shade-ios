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
	static let positionAnimationDuration: TimeInterval = 0.3
	static let headingAnimationDuration: TimeInterval = 0.25

	@AppStorage(UserDefaults.Key.IsNow) private var isNow = true
	@AppStorage(UserDefaults.Key.IsHere) private var isHere = true
	@AppStorage(UserDefaults.Key.PickedDate) private var pickedDate = Date.now
	@AppStorage(UserDefaults.Key.PickedLatitude) private var pickedLatitude: Double?
	@AppStorage(UserDefaults.Key.PickedLongitude) private var pickedLongitude: Double?
	@AppStorage(UserDefaults.Key.CompassEnabled) private var isCompassEnabled = false

	@State private var contrastingScheme: ColorScheme = .light
	@State private var showLocationPicker = false
	@State private var userRotation: Angle
	@State private var trackedHeading: Angle?
	@Environment(\.location) var location
	@Environment(\.locationAuthorization) var locationAuthorization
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

	var conditions: WeatherConditions? {
		isWeatherRelevant ? weather : nil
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

	func solarPosition(at date: Date, coordinate: CLLocationCoordinate2D) -> SolarPosition {
		ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)
	}

	public var body: some View {
		ZStack {
			content
			controls
		}
		.environment(\.colorScheme, contrastingScheme)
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

	@ViewBuilder
	var content: some View {
		if let coordinate {
			TimelineView(.everyMinute) { _ in
				scene(for: isNow ? .now : pickedDate, coordinate: coordinate)
			}
			.ignoresSafeArea()
		} else {
			MissingLocationView(
				authorization: locationAuthorization,
				useCurrentLocation: useCurrentLocation
			)
		}
	}

	var controls: some View {
		VStack(spacing: 0) {
			HStack(alignment: .top) {
				WeatherIndicatorView(conditions: conditions)
					.paddingLarge()
					.paddingMedium(.horizontal)
				Spacer()
				compassButton
					.paddingLarge()
					.paddingMedium(.horizontal)
			}
			Spacer()
			ShadeControlsView(selectLocation: presentLocationPicker)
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

	func scene(for date: Date, coordinate: CLLocationCoordinate2D) -> some View {
		let position = solarPosition(at: date, coordinate: coordinate)
		let aheadPosition = solarPosition(at: date + Self.gradientInterval, coordinate: coordinate)
		let cloudCover = conditions?.cloudCover ?? 0

		return ZStack {
			TimeOfDayBackground(
				top: position,
				bottom: aheadPosition,
				cloudCover: cloudCover
			)
			.animation(.easeInOut(duration: Self.positionAnimationDuration), value: position)
			.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)
			InteractiveShadeSizeView(
				solarPosition: position,
				cloudCover: cloudCover,
				heading: rotation.heading,
				userRotation: $userRotation
			)
		}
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
