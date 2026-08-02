import CoreLocation
import SwiftUI

struct LocationEnvironmentKey: EnvironmentKey {
	nonisolated(unsafe) static var defaultValue: CLLocation?
}

public extension EnvironmentValues {
	var location: CLLocation? {
		get { self[LocationEnvironmentKey.self] }
		set { self[LocationEnvironmentKey.self] = newValue }
	}
}
