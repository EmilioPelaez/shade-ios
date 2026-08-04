import CoreLocation
import Foundation

struct WeatherRefreshPolicy: Sendable {
	var minimumInterval: TimeInterval = 15 * 60
	var minimumDistance: CLLocationDistance = 5_000

	func shouldRefresh(
		lastFetch: Date?,
		lastCoordinate: CLLocationCoordinate2D?,
		now: Date,
		coordinate: CLLocationCoordinate2D
	) -> Bool {
		guard let lastFetch, let lastCoordinate else { return true }

		if now.timeIntervalSince(lastFetch) >= minimumInterval { return true }

		let last = CLLocation(latitude: lastCoordinate.latitude, longitude: lastCoordinate.longitude)
		let current = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)

		return current.distance(from: last) >= minimumDistance
	}
}
