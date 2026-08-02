import SwiftUI
import MapKit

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
				Annotation("", coordinate: coordinate) {
					Image(systemName: "mappin.circle.fill")
						.font(.title)
						.foregroundStyle(.red)
				}
			}
			.onTapGesture { point in
				guard let tapped = proxy.convert(point, from: .local) else { return }
				coordinate = tapped
			}
		}
	}
}

#Preview {
	LocationPickerView(coordinate: .constant(CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)))
}
