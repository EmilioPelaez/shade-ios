import SwiftUI
import MapKit
import UIToolKit

/// Picks a coordinate by tapping the map. `MapReader` converts the tap location
/// into a coordinate, so no UIKit bridging or custom gesture handling is needed.
struct LocationPickerView: View {
	@Binding var coordinate: CLLocationCoordinate2D
	@State private var camera: MapCameraPosition

	init(coordinate: Binding<CLLocationCoordinate2D>, span: CLLocationDistance = 5_000) {
		_coordinate = coordinate
		_camera = State(
			initialValue: .region(
				MKCoordinateRegion(
					center: coordinate.wrappedValue,
					latitudinalMeters: span,
					longitudinalMeters: span
				)
			)
		)
	}

	var body: some View {
		MapReader { proxy in
			Map(position: $camera) {
				Annotation("Selected location", coordinate: coordinate) {
					Image(systemName: "mappin.circle.fill")
						.font(.title)
						.foregroundStyle(.red)
						.accessibilityHidden(true)
				}
			}
			.mapStyle(.standard(pointsOfInterest: .excludingAll))
			.onTapGesture { point in
				guard let tapped = proxy.convert(point, from: .local) else { return }
				coordinate = tapped
			}
			.overlay(alignment: .top) {
				instructions
			}
			.accessibilityLabel("Map")
			.accessibilityValue(coordinate.accessibilityDescription)
			.accessibilityHint("Tap the map to choose a location")
		}
	}

	var instructions: some View {
		Text("Tap the map to choose a location")
			.font(.footnote)
			.paddingMedium()
			.glassEffect()
			.paddingMedium()
			.accessibilityHidden(true)
	}
}

#Preview {
	@Previewable @State var coordinate = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)

	NavigationStack {
		LocationPickerView(coordinate: $coordinate)
			.navigationTitle("Location")
			.navigationBarTitleDisplayMode(.inline)
	}
}
