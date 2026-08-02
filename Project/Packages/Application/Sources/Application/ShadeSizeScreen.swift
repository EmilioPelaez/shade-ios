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
				DatePicker("", selection: $selectedDate, displayedComponents: [.date])
					.datePickerStyle(.compact)
					.onChange(of: selectedDate) { _ in
						updateShadow()
					}

				Spacer()

				DatePicker("", selection: $selectedDate, displayedComponents: [.hourAndMinute])
					.datePickerStyle(.compact)
					.onChange(of: selectedDate) { _ in
						updateShadow()
					}
			}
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
