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
	/// Used until Core Location delivers a fix.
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

	/// Whether the screen is tracking the current time rather than a chosen one.
	@AppStorage(UserDefaults.Key.IsNow) private var isNow = true
	/// Whether the screen is following the device's location rather than a chosen one.
	@AppStorage(UserDefaults.Key.IsHere) private var isHere = true
	/// The date shown once the user has picked one; ignored while `isNow`.
	@AppStorage(UserDefaults.Key.PickedDate) private var pickedDateInterval = Date.now.timeIntervalSince1970
	/// The coordinate shown once the user has picked one; ignored while `isHere`.
	@AppStorage(UserDefaults.Key.PickedLatitude) private var pickedLatitude = ShadeSizeScreen.fallbackCoordinate.latitude
	@AppStorage(UserDefaults.Key.PickedLongitude) private var pickedLongitude = ShadeSizeScreen.fallbackCoordinate.longitude
	/// Written at the end of a drag rather than during it, so a rotation doesn't
	/// hit `UserDefaults` on every frame.
	@AppStorage(UserDefaults.Key.RotationDegrees) private var storedRotationDegrees = 0.0

	/// How far the post is turned, dragged horizontally by the user.
	@State private var rotation: Angle = .zero
	/// Where `rotation` stood when the current drag began.
	@State private var rotationAtDragStart: Angle = .zero
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@State private var showLocationPicker = false
	@Environment(\.location) var location
	@Environment(\.weather) var weather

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

	// The pickers need bindings, which the stored representations can't vend directly.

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

	/// Horizontal dragging spins the post. Only the drag's width is used, so a
	/// vertical wander doesn't tilt anything, and north stays put.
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

	/// Double tapping squares the post back up with north, taking the short way
	/// round rather than unwinding whole turns.
	private func resetRotation() {
		let upright = Angle.degrees(rotation.degrees.nearestFullTurn)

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
		// Outside the timeline closure: the coordinate doesn't depend on the tick,
		// and the provider's manager must not be rebuilt once a second.
		.weatherProvider(for: coordinate)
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

	/// The in-picker equivalent of the Here button: abandons the chosen place and
	/// goes back to following the device.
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
		// Only the current moment has weather. A picked date renders clear, since
		// forecasts aren't fetched and a stale sky would be a lie.
		let cloudCover = isNow ? (weather?.cloudCover ?? 0) : 0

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
				markURL: weather?.attribution?.darkMarkURL,
				legalPageURL: weather?.attribution?.legalPageURL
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
		.preference(
			key: ContrastingColorPreferenceKey.self,
			value: contrastingColor(top: position, bottom: aheadPosition, cloudCover: cloudCover)
		)
	}

	/// Averaged across the gradient's two ends rather than taken from either, so a
	/// single color has to work against the whole sky on screen.
	func contrastingColor(top: SolarPosition, bottom: SolarPosition, cloudCover: Double) -> Color {
		let luminance = [top, bottom]
			.map { SunIntensity.luminance(forElevation: $0.elevation, cloudCover: cloudCover) }
			.reduce(0, +) / 2

		return SunIntensity.contrastingColor(forLuminance: luminance)
	}

	/// The bottom chrome. `safeAreaInset` insets the content above it the way a
	/// real toolbar would; the glass container lets the capsules blend together.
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

	/// Freezes the currently displayed date before handing control to a picker, so
	/// the value doesn't jump at the moment tracking stops.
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
