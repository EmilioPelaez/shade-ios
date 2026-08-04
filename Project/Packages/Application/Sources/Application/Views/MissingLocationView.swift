import SwiftUI
import UIToolKit

struct MissingLocationView: View {
	let useCurrentLocation: () -> Void
	let selectLocation: () -> Void

	var body: some View {
		ContentUnavailableView {
			Label("No Location", systemImage: "location.slash")
		} description: {
			Text("Shade needs a location to work out where the sun is.")
		} actions: {
			VStack(spacing: .paddingMedium) {
				currentLocationButton
				selectLocationButton
			}
		}
	}

	var currentLocationButton: some View {
		Button(action: useCurrentLocation) {
			Label("Use Current Location", systemImage: "location.fill")
		}
		.buttonStyle(.glassProminent)
		.tint(.blue)
	}

	var selectLocationButton: some View {
		Button(action: selectLocation) {
			Label("Select a Location", systemImage: "mappin")
		}
		.buttonStyle(.glass)
	}
}

#Preview {
	MissingLocationView(useCurrentLocation: {}, selectLocation: {})
}
