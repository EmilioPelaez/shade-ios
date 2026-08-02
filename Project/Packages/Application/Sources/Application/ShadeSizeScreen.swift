import SwiftUI
import Logic
import Models
import ShadeViews
import Location
import CoreLocation

public struct ShadeSizeScreen: View {
	@State private var shadeSize: ShadeSize = ShadeSize(northing: -1.5, easting: -0.8)
	@State private var selectedDate = Date()
	@State private var solarPosition: SolarPosition?
	@State private var showDatePicker = false
	@State private var showTimePicker = false
	@Environment(\.location) var location

	public init() {}

	public var body: some View {
		ZStack {
			TimeOfDayBackground(solarPosition: solarPosition)

			VStack(spacing: 0) {
				Spacer()
				ShadeSizeView(shadeSize: shadeSize)
				Spacer()
			}
		}
		.toolbar {
			ToolbarItemGroup(placement: .bottomBar) {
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

				Spacer()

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
		.onChange(of: selectedDate) { _ in
			updateShadow()
		}
		.onAppear {
			updateShadow()
		}
	}

	private func updateShadow() {
		let coordinate = location?.coordinate ?? CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
		let position = ShadeCalculator.calculateSolarPosition(location: coordinate, date: selectedDate)
		self.solarPosition = position
		self.shadeSize = ShadeSize.calculate(from: position)
	}
}

#Preview {
	ShadeSizeScreen()
}
