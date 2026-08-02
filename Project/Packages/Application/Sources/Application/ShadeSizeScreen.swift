import SwiftUI
import Logic
import Models
import ShadeViews
import Location
import CoreLocation

public struct ShadeSizeScreen: View {
	/// Used until Core Location delivers a fix.
	static let fallbackCoordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)

	/// Whether the screen is tracking the current time rather than a chosen one.
	@State private var isNow = true
	/// The date shown once the user has picked one; ignored while `isNow`.
	@State private var pickedDate = Date()
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@Environment(\.location) var location

	public init() {}

	var coordinate: CLLocationCoordinate2D {
		location?.coordinate ?? Self.fallbackCoordinate
	}

	public var body: some View {
		NavigationStack {
			// The timeline is always present, even when showing a picked date, so
			// that switching modes doesn't change view identity and dismiss a
			// popover the user just opened.
			TimelineView(.periodic(from: .now, by: 1)) { context in
				content(for: isNow ? context.date : pickedDate)
			}
		}
	}

	func content(for date: Date) -> some View {
		let solarPosition = ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)

		return ZStack {
			TimeOfDayBackground(solarPosition: solarPosition)
				.animation(.easeInOut(duration: 0.3), value: solarPosition)

			VStack(spacing: 0) {
				Spacer()
				ShadeSizeView(shadeSize: .calculate(from: solarPosition))
				Spacer()
			}
		}
		.toolbar {
			// Fixed spacers break the bottom bar's shared background, giving each
			// button its own capsule; the trailing flexible one keeps them left.
			ToolbarItem(placement: .bottomBar) { nowButton }
			ToolbarSpacer(.fixed, placement: .bottomBar)
			ToolbarItem(placement: .bottomBar) { datePickerButton(for: date) }
			ToolbarSpacer(.fixed, placement: .bottomBar)
			ToolbarItem(placement: .bottomBar) { timePickerButton(for: date) }
			ToolbarSpacer(.flexible, placement: .bottomBar)
		}
	}

	@ViewBuilder
	var nowButton: some View {
		let button = Button {
			isNow = true
		} label: {
			Text("Now")
		}

		if isNow {
			button
				.buttonStyle(.glassProminent)
				.tint(.blue)
		} else {
			button
		}
	}

	func datePickerButton(for date: Date) -> some View {
		Button {
			stopTrackingNow(from: date)
			showDatePicker = true
		} label: {
			Text(date.formatted(date: .abbreviated, time: .omitted))
		}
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
			Text(date.formatted(date: .omitted, time: .shortened))
		}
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
}

#Preview {
	ShadeSizeScreen()
		.environment(\.location, CLLocation(latitude: 51.5074, longitude: -0.1278))
}
