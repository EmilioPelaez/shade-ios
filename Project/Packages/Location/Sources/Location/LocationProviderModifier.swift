import SwiftUI

struct LocationProviderViewModifier: ViewModifier {
	@State private var locationManager = LocationManager()
	@State private var isHeadingEnabled = false

	func body(content: Content) -> some View {
		content
			.onAppear(perform: startIfAuthorized)
			.onDisappear(perform: stop)
			.onChange(of: isHeadingEnabled, initial: true, updateHeadingUpdates)
			.environment(\.location, locationManager.location)
			.environment(\.locationAuthorization, locationManager.authorization)
			.environment(\.requestLocation, RequestLocationAction(requestLocation))
			.environment(\.heading, locationManager.heading)
			.environment(\.enableHeading, HeadingToggle { isHeadingEnabled = true })
			.environment(\.disableHeading, HeadingToggle { isHeadingEnabled = false })
	}

	private func startIfAuthorized() {
		guard locationManager.isAuthorized else { return }
		locationManager.start()
	}

	private func stop() {
		locationManager.stop()
		locationManager.stopHeading()
	}

	private func requestLocation() {
		locationManager.requestAuthorization()
		locationManager.start()
	}

	private func updateHeadingUpdates(_: Bool, _ isEnabled: Bool) {
		if isEnabled {
			locationManager.startHeading()
		} else {
			locationManager.stopHeading()
		}
	}
}

public extension View {
	func locationProvider() -> some View {
		modifier(LocationProviderViewModifier())
	}
}
