import CoreLocation
import SwiftUI

struct LocationEnvironmentKey: EnvironmentKey {
	static let defaultValue: CLLocation? = nil
}

public extension EnvironmentValues {
	var location: CLLocation? {
		get { self[LocationEnvironmentKey.self] }
		set { self[LocationEnvironmentKey.self] = newValue }
	}
}
