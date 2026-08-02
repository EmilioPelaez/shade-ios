import SwiftUI
import Logic
import Models
import ShadeViews
import Location
import CoreLocation

public struct ShadeSizeScreen: View {
	/// Used until Core Location delivers a fix.
	static let fallbackCoordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)

	@State private var selectedDate = Date()
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@Environment(\.location) var location

	public init() {}

	var coordinate: CLLocationCoordinate2D {
		location?.coordinate ?? Self.fallbackCoordinate
	}

	var solarPosition: SolarPosition {
		ShadeCalculator.calculateSolarPosition(location: coordinate, date: selectedDate)
	}

	var shadeSize: ShadeSize {
		.calculate(from: solarPosition)
	}

	public var body: some View {
		NavigationStack {
			ZStack {
				TimeOfDayBackground(solarPosition: solarPosition)
					.animation(.easeInOut(duration: 0.3), value: solarPosition)

				VStack(spacing: 0) {
					Spacer()
					ShadeSizeView(shadeSize: shadeSize)
					Spacer()
				}
			}
			.toolbar {
				ToolbarItemGroup(placement: .bottomBar) {
					datePickerButton
					Spacer()
					timePickerButton
				}
			}
		}
	}

	var datePickerButton: some View {
		Button {
			showDatePicker = true
		} label: {
			Text(selectedDate.formatted(date: .abbreviated, time: .omitted))
		}
		.popover(isPresented: $showDatePicker) {
			DatePicker("Date", selection: $selectedDate, displayedComponents: [.date])
				.datePickerStyle(.graphical)
				.labelsHidden()
				.frame(width: 320)
				.padding()
				.presentationCompactAdaptation(.popover)
		}
	}

	var timePickerButton: some View {
		Button {
			showTimePicker = true
		} label: {
			Text(selectedDate.formatted(date: .omitted, time: .shortened))
		}
		.popover(isPresented: $showTimePicker) {
			DatePicker("Time", selection: $selectedDate, displayedComponents: [.hourAndMinute])
				.datePickerStyle(.wheel)
				.labelsHidden()
				.frame(width: 240)
				.padding()
				.presentationCompactAdaptation(.popover)
		}
	}
}

#Preview {
	ShadeSizeScreen()
		.environment(\.location, CLLocation(latitude: 51.5074, longitude: -0.1278))
}
