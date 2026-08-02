import SwiftUI
import Logic
import Models
import ShadeViews
import CoreLocation

public struct ShadeSizeScreen: View {
	@State private var location = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
	@State private var date = Date()
	@State private var solarPosition: SolarPosition?
	@State private var shadeSize: ShadeSize?

	public init() {}

	public var body: some View {
		VStack(spacing: 16) {
			// Date and time picker
			VStack(alignment: .leading, spacing: 8) {
				Text("Location & Time")
					.font(.headline)

				HStack {
					VStack(alignment: .leading, spacing: 4) {
						Text("Latitude")
							.font(.caption)
							.foregroundStyle(.secondary)
						TextField("Latitude", value: $location.latitude, format: .number)
							.textFieldStyle(.roundedBorder)
					}

					VStack(alignment: .leading, spacing: 4) {
						Text("Longitude")
							.font(.caption)
							.foregroundStyle(.secondary)
						TextField("Longitude", value: $location.longitude, format: .number)
							.textFieldStyle(.roundedBorder)
					}
				}

				DatePicker("Date & Time", selection: $date, displayedComponents: [.date, .hourAndMinute])
					.datePickerStyle(.compact)

				Button(action: calculateShadow) {
					HStack {
						Image(systemName: "sun.max.fill")
						Text("Calculate Solar Position")
					}
					.frame(maxWidth: .infinity)
					.padding(12)
					.background(Color.blue)
					.foregroundColor(.white)
					.cornerRadius(8)
				}
			}
			.padding(12)
			.background(Color(.systemGray6))
			.cornerRadius(8)

			// Shadow visualization
			if let shadeSize = shadeSize {
				VStack(spacing: 12) {
					Text("Shadow Visualization")
						.font(.headline)

					ShadeSizeView(shadeSize: shadeSize)
						.frame(height: 400)

					if let solarPosition = solarPosition {
						HStack(spacing: 16) {
							VStack(alignment: .leading, spacing: 4) {
								Text("Elevation")
									.font(.caption)
									.foregroundStyle(.secondary)
								Text(String(format: "%.1f°", solarPosition.elevation))
									.font(.body)
									.fontWeight(.semibold)
							}
							.frame(maxWidth: .infinity, alignment: .leading)

							VStack(alignment: .leading, spacing: 4) {
								Text("Azimuth")
									.font(.caption)
									.foregroundStyle(.secondary)
								Text(String(format: "%.1f°", solarPosition.azimuth))
									.font(.body)
									.fontWeight(.semibold)
							}
							.frame(maxWidth: .infinity, alignment: .leading)

							VStack(alignment: .leading, spacing: 4) {
								Text("Shadow Length")
									.font(.caption)
									.foregroundStyle(.secondary)
								Text(String(format: "%.2f m", sqrt(shadeSize.northing * shadeSize.northing + shadeSize.easting * shadeSize.easting)))
									.font(.body)
									.fontWeight(.semibold)
							}
							.frame(maxWidth: .infinity, alignment: .leading)
						}
						.padding(12)
						.background(Color(.systemGray6))
						.cornerRadius(8)
					}
				}
			} else {
				VStack(spacing: 12) {
					Image(systemName: "sun.haze")
						.font(.system(size: 48))
						.foregroundStyle(.gray)
					Text("Calculate solar position to see shadow")
						.foregroundStyle(.secondary)
				}
				.frame(maxHeight: .infinity)
				.frame(maxWidth: .infinity)
			}

			Spacer()
		}
		.padding(16)
		.navigationTitle("Shade Calculator")
		.onAppear {
			calculateShadow()
		}
	}

	private func calculateShadow() {
		let position = ShadeCalculator.calculateSolarPosition(location: location, date: date)
		self.solarPosition = position
		self.shadeSize = ShadeSize.calculate(from: position)
	}
}

#Preview {
	NavigationStack {
		ShadeSizeScreen()
	}
}
