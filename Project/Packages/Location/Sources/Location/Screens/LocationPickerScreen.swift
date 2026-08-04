import SwiftUI
import MapKit
import UIToolKit

public struct LocationPickerScreen: View {
	@State private var coordinate: CLLocationCoordinate2D?
	@State private var camera: MapCameraPosition

	let onDone: (LocationResult) -> Void

	public init(
		coordinate: CLLocationCoordinate2D?,
		span: CLLocationDistance = 5_000,
		onDone: @escaping (LocationResult) -> Void
	) {
		_coordinate = State(initialValue: coordinate)
		_camera = State(
			initialValue: coordinate.map {
				.region(
					MKCoordinateRegion(
						center: $0,
						latitudinalMeters: span,
						longitudinalMeters: span
					)
				)
			} ?? .automatic
		)
		self.onDone = onDone
	}

	public var body: some View {
		NavigationStack {
			map
				.navigationTitle("Location")
				#if os(iOS)
				.navigationBarTitleDisplayMode(.inline)
				#endif
				.safeAreaInset(edge: .bottom) {
					myLocationButton
				}
				.toolbar {
					ToolbarItem(placement: .confirmationAction) {
						doneButton
					}
				}
		}
	}

	var map: some View {
		MapReader { proxy in
			Map(position: $camera) {
				if let coordinate {
					Annotation("Selected location", coordinate: coordinate) {
						Image(systemName: "mappin.circle.fill")
							.font(.title)
							.foregroundStyle(.red)
							.accessibilityHidden(true)
					}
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
			.accessibilityValue(coordinate?.accessibilityDescription ?? "No location selected")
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

	var doneButton: some View {
		Button("Done") {
			guard let coordinate else { return }
			onDone(.coordinates(coordinate))
		}
		.disabled(coordinate == nil)
	}

	var myLocationButton: some View {
		Button {
			onDone(.currentLocation)
		} label: {
			Label("My Location", systemImage: "location.fill")
		}
		.buttonStyle(.glassProminent)
		.tint(.blue)
		.paddingMedium()
	}
}

#Preview("Preselected") {
	LocationPickerScreen(coordinate: CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)) { _ in }
}

#Preview("No selection") {
	LocationPickerScreen(coordinate: nil) { _ in }
}
