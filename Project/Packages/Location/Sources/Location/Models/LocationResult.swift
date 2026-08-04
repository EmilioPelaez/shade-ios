import CoreLocation

public enum LocationResult: Sendable {
	case currentLocation
	case coordinates(CLLocationCoordinate2D)
}
