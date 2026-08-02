import SwiftUI

struct LocationProviderViewModifier: ViewModifier {
	@State private var locationManager = LocationManager()

	func body(content: Content) -> some View {
		content
			.onAppear {
				locationManager.requestAuthorization()
				locationManager.start()
			}
			.onDisappear(perform: locationManager.stop)
			.environment(\.location, locationManager.location)
	}
}

public extension View {
	func locationProvider() -> some View {
		modifier(LocationProviderViewModifier())
	}
}
