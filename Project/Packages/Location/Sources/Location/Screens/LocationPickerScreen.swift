import SwiftUI
import MapKit
import UIToolKit

public struct LocationPickerScreen: View {
	let initialCoordinate: CLLocationCoordinate2D?

	@State private var pickedCoordinate: CLLocationCoordinate2D?
	@State private var camera: MapCameraPosition

	@Environment(\.dismiss) private var dismiss

	let onDone: (LocationResult) -> Void

	public init(
		coordinate: CLLocationCoordinate2D?,
		span: CLLocationDistance = 5_000,
		onDone: @escaping (LocationResult) -> Void
	) {
		initialCoordinate = coordinate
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

	var coordinate: CLLocationCoordinate2D? {
		pickedCoordinate ?? initialCoordinate
	}

	public var body: some View {
		NavigationStack {
			map
				.navigationTitle("Select Location")
				#if os(iOS)
				.navigationBarTitleDisplayMode(.inline)
				#endif
				.safeAreaInset(edge: .bottom) {
					myLocationButton
				}
				.toolbar {
					if pickedCoordinate != nil {
						ToolbarItem(placement: .cancellationAction) {
							closeButton
						}
						ToolbarItem(placement: .confirmationAction) {
							doneButton
						}
					} else {
						ToolbarItem(placement: .confirmationAction) {
							closeButton
						}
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
				pickedCoordinate = tapped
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

	@ViewBuilder
	var doneButton: some View {
		if let pickedCoordinate {
			Button("Done", role: .confirm) {
				onDone(.coordinates(pickedCoordinate))
			}
		}
	}

	var cancelButton: some View {
		Button("Cancel", systemImage: "xmark", role: .cancel, action: dismiss.callAsFunction)
			.labelsHidden()
	}
	
	var closeButton: some View {
		Button("Close", systemImage: "xmark", role: .close, action: dismiss.callAsFunction)
			.labelsHidden()
			.buttonStyle(.plain)
	}

	var myLocationButton: some View {
		Button {
			onDone(.currentLocation)
		} label: {
			Label("My Location", systemImage: "location.fill")
				.font(.title2)
				.paddingMedium(.horizontal)
				.paddingSmall(.vertical)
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
