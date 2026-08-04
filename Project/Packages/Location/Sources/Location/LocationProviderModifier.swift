import SwiftUI

struct LocationProviderViewModifier: ViewModifier {
	@State private var locationManager = LocationManager()

	func body(content: Content) -> some View {
		content
			.onAppear(perform: startIfAuthorized)
			.onDisappear(perform: locationManager.stop)
			.environment(\.location, locationManager.location)
			.environment(\.requestLocation, RequestLocationAction(requestLocation))
	}

	private func startIfAuthorized() {
		guard locationManager.isAuthorized else { return }
		locationManager.start()
	}

	private func requestLocation() {
		locationManager.requestAuthorization()
		locationManager.start()
	}
}

public extension View {
	func locationProvider() -> some View {
		modifier(LocationProviderViewModifier())
	}
}
