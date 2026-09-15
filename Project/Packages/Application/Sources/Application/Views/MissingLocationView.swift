import SwiftUI
import Location
import UIToolKit

#if os(iOS)
import UIKit
#endif

struct MissingLocationView: View {
	static let gracePeriod: Duration = .seconds(5)

	let authorization: LocationAuthorization
	let useCurrentLocation: () -> Void

	@State private var waitingForLocation = true

	@Environment(\.openURL) private var openURL

	var title: String {
		authorization == .authorized ? "No Location" : "Location Access"
	}

	var message: String {
		switch authorization {
		case .notDetermined:
			"Shade needs your location to work out where the sun is."
		case .denied:
			"Shade needs your location to work out where the sun is. You can allow it in Settings."
		case .authorized:
			"Unable to retrieve your location."
		}
	}

	var body: some View {
		content
			.task(id: authorization) {
				guard authorization == .authorized else { return }

				try? await Task.sleep(for: Self.gracePeriod)
				waitingForLocation = false
			}
	}

	@ViewBuilder
	var content: some View {
		if authorization == .authorized, waitingForLocation {
			ProgressView {
				Text("Finding your location")
			}
		} else {
			unavailableView
		}
	}

	var unavailableView: some View {
		ContentUnavailableView {
			Label(title, systemImage: "location.slash")
		} description: {
			Text(message)
		} actions: {
			switch authorization {
			case .notDetermined: allowPermissionButton
			case .denied: settingsButton
			case .authorized: EmptyView()
			}
		}
	}

	var allowPermissionButton: some View {
		Button(action: useCurrentLocation) {
			Label("Allow Permission", systemImage: "location.fill")
		}
		.buttonStyle(.glassProminent)
		.tint(.blue)
	}

	@ViewBuilder
	var settingsButton: some View {
		if let settingsURL {
			Button {
				openURL(settingsURL)
			} label: {
				Label("Open Settings", systemImage: "gear")
			}
			.buttonStyle(.glassProminent)
			.tint(.blue)
		}
	}

	var settingsURL: URL? {
		#if os(iOS)
		URL(string: UIApplication.openSettingsURLString)
		#else
		URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")
		#endif
	}
}

#Preview("Not determined") {
	MissingLocationView(authorization: .notDetermined, useCurrentLocation: {})
}

#Preview("Denied") {
	MissingLocationView(authorization: .denied, useCurrentLocation: {})
}

#Preview("Authorized") {
	MissingLocationView(authorization: .authorized, useCurrentLocation: {})
}
