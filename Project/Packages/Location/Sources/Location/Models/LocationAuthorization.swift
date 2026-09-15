import CoreLocation

public enum LocationAuthorization: Sendable {
	case notDetermined
	case denied
	case authorized

	init(_ status: CLAuthorizationStatus) {
		switch status {
		case .authorizedWhenInUse, .authorizedAlways: self = .authorized
		case .notDetermined: self = .notDetermined
		default: self = .denied
		}
	}
}
