import SwiftUI
import Logic
import Models
import ShadeViews
import Location
import CoreLocation
import UIToolKit

public struct ShadeSizeScreen: View {
	/// Used until Core Location delivers a fix.
	static let fallbackCoordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
	/// How far either side of the shown time the background gradient reaches.
	static let gradientInterval: TimeInterval = 30 * 60
	/// Degrees the post turns per point dragged, so a half-screen swipe is about
	/// a quarter turn.
	static let degreesPerPoint = 0.5

	/// Whether the screen is tracking the current time rather than a chosen one.
	@State private var isNow = true
	/// The date shown once the user has picked one; ignored while `isNow`.
	@State private var pickedDate = Date()
	/// Whether the screen is following the device's location rather than a chosen one.
	@State private var isHere = true
	/// The coordinate shown once the user has picked one; ignored while `isHere`.
	@State private var pickedCoordinate = ShadeSizeScreen.fallbackCoordinate
	/// How far the post is turned, dragged horizontally by the user.
	@State private var rotation: Angle = .zero
	/// Where `rotation` stood when the current drag began.
	@State private var rotationAtDragStart: Angle = .zero
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@State private var showLocationPicker = false
	@Environment(\.location) var location

	public init() {}

	var coordinate: CLLocationCoordinate2D {
		guard isHere else { return pickedCoordinate }
		return location?.coordinate ?? Self.fallbackCoordinate
	}

	func solarPosition(at date: Date) -> SolarPosition {
		ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)
	}

	/// Horizontal dragging spins the post. Only the drag's width is used, so a
	/// vertical wander doesn't tilt anything, and north stays put.
	var rotationDrag: some Gesture {
		DragGesture()
			.onChanged { value in
				rotation = rotationAtDragStart + .degrees(value.translation.width * Self.degreesPerPoint)
			}
			.onEnded { _ in
				rotationAtDragStart = rotation
			}
	}

	/// Double tapping squares the post back up with north.
	private func resetRotation() {
		withAnimation(.easeInOut(duration: 0.3)) {
			rotation = .zero
		}
		rotationAtDragStart = .zero
	}

	public var body: some View {
		NavigationStack {
			// The timeline is always present, even when showing a picked date, so
			// that switching modes doesn't change view identity and dismiss a
			// popover the user just opened.
			TimelineView(.periodic(from: .now, by: 1)) { context in
				content(for: isNow ? context.date : pickedDate)
			}
			.navigationTitle("Shade")
		}
		// Presented from outside the timeline so the map isn't torn down and
		// rebuilt on every tick.
		.sheet(isPresented: $showLocationPicker) {
			locationPickerSheet
		}
	}

	var locationPickerSheet: some View {
		NavigationStack {
			LocationPickerView(coordinate: $pickedCoordinate)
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

		return ZStack {
			TimeOfDayBackground(
				top: solarPosition(at: date - Self.gradientInterval),
				bottom: solarPosition(at: date + Self.gradientInterval)
			)
			.animation(.easeInOut(duration: 0.3), value: position)

			VStack(spacing: 0) {
				Spacer()
				ShadeSizeView(shadeSize: .calculate(from: position), rotation: rotation)
					.animation(.easeInOut(duration: 0.3), value: position)
				Spacer()
			}
		}
		.contentShape(Rectangle())
		.onTapGesture(count: 2, perform: resetRotation)
		.gesture(rotationDrag)
		.overlay(alignment: .topTrailing) {
			NorthIndicatorView()
				.paddingLarge()
				.paddingMedium(.horizontal)
		}
		.safeAreaInset(edge: .bottom) {
			controls(for: date)
		}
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
			stopFollowingHere()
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
			DatePicker("Date", selection: $pickedDate, displayedComponents: [.date])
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
			DatePicker("Time", selection: $pickedDate, displayedComponents: [.hourAndMinute])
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

	/// The location equivalent of `stopTrackingNow(from:)`: seeds the picker with
	/// wherever the map is currently centred before it takes over.
	private func stopFollowingHere() {
		guard isHere else { return }
		pickedCoordinate = coordinate
		isHere = false
	}
}

#Preview {
	ShadeSizeScreen()
		.environment(\.location, CLLocation(latitude: 51.5074, longitude: -0.1278))
}
