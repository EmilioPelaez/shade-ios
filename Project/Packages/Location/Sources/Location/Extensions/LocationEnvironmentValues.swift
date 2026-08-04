import CoreLocation
import SwiftUI

struct LocationEnvironmentKey: EnvironmentKey {
	static let defaultValue: CLLocation? = nil
}

struct RequestLocationEnvironmentKey: EnvironmentKey {
	static let defaultValue = RequestLocationAction()
}

public extension EnvironmentValues {
	var location: CLLocation? {
		get { self[LocationEnvironmentKey.self] }
		set { self[LocationEnvironmentKey.self] = newValue }
	}

	var requestLocation: RequestLocationAction {
		get { self[RequestLocationEnvironmentKey.self] }
		set { self[RequestLocationEnvironmentKey.self] = newValue }
	}
}
