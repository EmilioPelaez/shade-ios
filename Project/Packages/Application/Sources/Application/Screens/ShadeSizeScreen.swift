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
	static let fallbackCoordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
	/// How far ahead of the shown time the background gradient reaches: the top of
	/// the sky is now, the bottom is where it's heading.
	static let gradientInterval: TimeInterval = 30 * 60
	/// Weather isn't a sun-speed event; crossfading it as fast as the sun moves
	/// would read as a glitch rather than as the sky changing.
	static let weatherAnimationDuration: TimeInterval = 1.5
	/// Degrees the post turns per point dragged, so a half-screen swipe is about
	/// a quarter turn.
	static let degreesPerPoint = 0.5

	@AppStorage(UserDefaults.Key.IsNow) private var isNow = true
	@AppStorage(UserDefaults.Key.IsHere) private var isHere = true
	@AppStorage(UserDefaults.Key.PickedDate) private var pickedDateInterval = Date.now.timeIntervalSince1970
	@AppStorage(UserDefaults.Key.PickedLatitude) private var pickedLatitude = ShadeSizeScreen.fallbackCoordinate.latitude
	@AppStorage(UserDefaults.Key.PickedLongitude) private var pickedLongitude = ShadeSizeScreen.fallbackCoordinate.longitude
	/// Written at the end of a drag rather than during it, so a rotation doesn't
	/// hit `UserDefaults` on every frame.
	@AppStorage(UserDefaults.Key.RotationDegrees) private var storedRotationDegrees = 0.0

	@State private var rotation: Angle = .zero
	@State private var rotationAtDragStart: Angle = .zero
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@State private var showLocationPicker = false
	@Environment(\.location) var location
	@Environment(\.weather) var weather
	@Environment(\.enableWeather) private var enableWeather
	@Environment(\.disableWeather) private var disableWeather

	public init() {
		// Seeded here rather than in `onAppear`, which fires on every appearance:
		// the restore should happen once, at launch. Assigning into the live view
		// would also land in an animated transaction and spin the post round to the
		// stored angle; folding to (-180, 180] keeps it equivalent but bounded.
		let stored = UserDefaults.standard.double(forKey: UserDefaults.Key.RotationDegrees)
		let restored = Angle.degrees(stored.wrappedToHalfTurn)

		_rotation = State(initialValue: restored)
		_rotationAtDragStart = State(initialValue: restored)
	}

	var coordinate: CLLocationCoordinate2D {
		guard isHere else { return pickedCoordinate }
		return location?.coordinate ?? Self.fallbackCoordinate
	}

	/// The provider only ever reports the current place at the current moment, so
	/// that's the only combination the sky can honestly reflect. A picked date or
	/// a picked place renders clear rather than borrowing conditions from
	/// somewhere — or somewhen — else.
	var isWeatherRelevant: Bool {
		isNow && isHere
	}

	var pickedDate: Date {
		get { Date(timeIntervalSince1970: pickedDateInterval) }
		nonmutating set { pickedDateInterval = newValue.timeIntervalSince1970 }
	}

	var pickedCoordinate: CLLocationCoordinate2D {
		get { CLLocationCoordinate2D(latitude: pickedLatitude, longitude: pickedLongitude) }
		nonmutating set {
			pickedLatitude = newValue.latitude
			pickedLongitude = newValue.longitude
		}
	}

	var pickedDateBinding: Binding<Date> {
		Binding(get: { pickedDate }, set: { pickedDate = $0 })
	}

	var pickedCoordinateBinding: Binding<CLLocationCoordinate2D> {
		Binding(
			get: { pickedCoordinate },
			set: { newValue in
				pickedCoordinate = newValue
				// Choosing on the map is what commits to a fixed location. Opening
				// the picker and dismissing it without choosing leaves Here alone.
				isHere = false
			}
		)
	}

	func solarPosition(at date: Date) -> SolarPosition {
		ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)
	}

	var rotationDrag: some Gesture {
		// `minimumDistance: 0` removes the default ten point dead zone, which
		// otherwise swallows the start of the drag and then jumps to catch up.
		DragGesture(minimumDistance: 0)
			.onChanged { value in
				rotation = rotationAtDragStart + .degrees(value.translation.width * Self.degreesPerPoint)
			}
			.onEnded { _ in
				rotationAtDragStart = rotation
				storedRotationDegrees = rotation.degrees
			}
	}

	private func resetRotation() {
		let upright = Angle.degrees(rotation.degrees.nearestQuarterTurn)

		withAnimation(.easeInOut(duration: 0.3)) {
			rotation = upright
		}
		rotationAtDragStart = upright
		storedRotationDegrees = upright.degrees
	}

	public var body: some View {
		// The timeline is always present, even when showing a picked date, so that
		// switching modes doesn't change view identity and dismiss a popover the
		// user just opened.
		TimelineView(.periodic(from: .now, by: 1)) { context in
			content(for: isNow ? context.date : pickedDate)
		}
		// Outside the timeline closure: relevance doesn't depend on the tick, so
		// this must not re-evaluate once a second. `initial` covers a launch
		// straight into Now and Here, where nothing changes to trigger it.
		.onChange(of: isWeatherRelevant, initial: true) { _, isRelevant in
			if isRelevant {
				enableWeather()
			} else {
				disableWeather()
			}
		}
		// Presented from outside the timeline so the map isn't torn down and
		// rebuilt on every tick.
		.sheet(isPresented: $showLocationPicker) {
			locationPickerSheet
		}
	}

	var locationPickerSheet: some View {
		NavigationStack {
			LocationPickerView(coordinate: pickedCoordinateBinding)
				.navigationTitle("Location")
				.navigationBarTitleDisplayMode(.inline)
				.safeAreaInset(edge: .bottom) {
					myLocationButton
				}
				.toolbar {
					ToolbarItem(placement: .confirmationAction) {
						Button("Done") { showLocationPicker = false }
					}
				}
		}
	}

	var myLocationButton: some View {
		Button {
			isHere = true
			showLocationPicker = false
		} label: {
			Label("My Location", systemImage: "location.fill")
		}
		.buttonStyle(.control(selected: true))
		.paddingMedium()
	}

	func content(for date: Date) -> some View {
		let position = solarPosition(at: date)
		let aheadPosition = solarPosition(at: date + Self.gradientInterval)
		// Dropped whenever the reading isn't the reading for what's on screen.
		// Fetching is already switched off in that case, so this guards against
		// the last one lingering rather than against a request. Taking the whole
		// value rather than just the cover also pulls the attribution, which hides
		// the indicator instead of marking a clear sky as Apple Weather data.
		let conditions = isWeatherRelevant ? weather : nil
		let cloudCover = conditions?.cloudCover ?? 0
		// Resolved once here and shared by everything drawn over the sky, so the
		// tint, the mark variant and the published preference can't disagree about
		// how bright the sky currently is.
		let luminance = skyLuminance(top: position, bottom: aheadPosition, cloudCover: cloudCover)
		let isSkyDark = SunIntensity.isDark(forLuminance: luminance)
		let contrastingColor = SunIntensity.contrastingColor(forLuminance: luminance)

		return ZStack {
			TimeOfDayBackground(
				top: position,
				bottom: aheadPosition,
				cloudCover: cloudCover
			)
			.animation(.easeInOut(duration: 0.3), value: position)
			.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)

			VStack(spacing: 0) {
				Spacer()
				ShadeSizeView(
					shadeSize: .calculate(from: position),
					rotation: rotation,
					sunElevation: position.elevation,
					cloudCover: cloudCover
				)
				.animation(.easeInOut(duration: 0.3), value: position)
				.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)
				Spacer()
			}
		}
		.contentShape(Rectangle())
		.onTapGesture(count: 2, perform: resetRotation)
		// Simultaneous, so the drag doesn't have to wait for the double tap to be
		// ruled out before it starts tracking.
		.simultaneousGesture(rotationDrag)
		.overlay(alignment: .topLeading) {
			// No `allowsHitTesting(false)` here, unlike the north indicator: the
			// legal link has to stay tappable, so this corner does swallow drags.
			WeatherIndicatorView(
				cloudCover: cloudCover,
				temperature: conditions?.temperature,
				// Apple ships the mark in two colorways for exactly this reason;
				// which one to use is the same question the tint answers. The names
				// describe the background the mark is *for*, not the mark's own
				// color, so the dark one is the pale mark that a night sky needs.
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
				// Applied after the gestures above, so without this it would sit on
				// top of them and swallow drags started in this corner.
				.allowsHitTesting(false)
		}
		.safeAreaInset(edge: .bottom) {
			controls(for: date)
		}
		.preference(key: ContrastingColorPreferenceKey.self, value: contrastingColor)
	}

	/// Averaged across the gradient's two ends rather than taken from either, so a
	/// single answer has to work against the whole sky on screen.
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
		Button {
			isHere = true
		} label: {
			Label("Here", systemImage: "location.fill")
		}
		.buttonStyle(.control(selected: isHere))
	}

	var locationPickerButton: some View {
		Button {
			// Seed the map where we're currently showing, without leaving Here mode.
			pickedCoordinate = coordinate
			showLocationPicker = true
		} label: {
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
