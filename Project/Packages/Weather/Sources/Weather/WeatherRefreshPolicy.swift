import CoreLocation
import Foundation

/// Decides when a weather fetch is worth making.
///
/// The screen re-evaluates once a second, and WeatherKit bills per request, so
/// the answer is almost always no. `now` is a parameter rather than read from
/// the clock so this stays a pure function and its tests need no waiting.
struct WeatherRefreshPolicy: Sendable {
	/// Roughly how often WeatherKit's own current conditions change; asking more
	/// often returns the same values.
	var minimumInterval: TimeInterval = 15 * 60
	/// Weather doesn't meaningfully differ across a few kilometres.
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
