import CoreLocation
import SwiftUI

struct LocationEnvironmentKey: EnvironmentKey {
	static let defaultValue: CLLocation? = nil
}

struct LocationAuthorizationEnvironmentKey: EnvironmentKey {
	static let defaultValue = LocationAuthorization.notDetermined
}

struct RequestLocationEnvironmentKey: EnvironmentKey {
	static let defaultValue = RequestLocationAction()
}

struct HeadingEnvironmentKey: EnvironmentKey {
	static let defaultValue: Angle? = nil
}

struct EnableHeadingEnvironmentKey: EnvironmentKey {
	static let defaultValue = HeadingToggle()
}

struct DisableHeadingEnvironmentKey: EnvironmentKey {
	static let defaultValue = HeadingToggle()
}

public extension EnvironmentValues {
	var location: CLLocation? {
		get { self[LocationEnvironmentKey.self] }
		set { self[LocationEnvironmentKey.self] = newValue }
	}

	var locationAuthorization: LocationAuthorization {
		get { self[LocationAuthorizationEnvironmentKey.self] }
		set { self[LocationAuthorizationEnvironmentKey.self] = newValue }
	}

	var requestLocation: RequestLocationAction {
		get { self[RequestLocationEnvironmentKey.self] }
		set { self[RequestLocationEnvironmentKey.self] = newValue }
	}

	var heading: Angle? {
		get { self[HeadingEnvironmentKey.self] }
		set { self[HeadingEnvironmentKey.self] = newValue }
	}

	var enableHeading: HeadingToggle {
		get { self[EnableHeadingEnvironmentKey.self] }
		set { self[EnableHeadingEnvironmentKey.self] = newValue }
	}

	var disableHeading: HeadingToggle {
		get { self[DisableHeadingEnvironmentKey.self] }
		set { self[DisableHeadingEnvironmentKey.self] = newValue }
	}
}
