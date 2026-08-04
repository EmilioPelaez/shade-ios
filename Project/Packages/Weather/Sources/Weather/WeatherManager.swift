import CoreLocation
import Foundation
import Observation
import WeatherKit

@MainActor
@Observable
public class WeatherManager {

	public private(set) var conditions: WeatherConditions?

	private let service = WeatherService.shared
	private let policy = WeatherRefreshPolicy()

	private var lastFetch: Date?
	private var lastCoordinate: CLLocationCoordinate2D?
	/// Coalesces overlapping calls so a burst of view updates can't fan out into
	/// several concurrent requests.
	private var inFlight: Task<Void, Never>?
	/// The marks never change, so they're fetched once and reused.
	private var attribution: WeatherAttributionInfo?

	public init() {}

	func refresh(for coordinate: CLLocationCoordinate2D) async {
		await inFlight?.value

		guard policy.shouldRefresh(
			lastFetch: lastFetch,
			lastCoordinate: lastCoordinate,
			now: .now,
			coordinate: coordinate
		) else { return }

		let task = Task { await fetch(for: coordinate) }
		inFlight = task
		await task.value
		inFlight = nil
	}

	private func fetch(for coordinate: CLLocationCoordinate2D) async {
		let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)

		do {
			// `.current` alone, so the hourly and daily payloads this app doesn't
			// use aren't downloaded.
			let current = try await service.weather(for: location, including: .current)

			if attribution == nil {
				attribution = try? await loadAttribution()
			}

			lastFetch = .now
			lastCoordinate = coordinate
			conditions = WeatherConditions(
				cloudCover: current.cloudCover,
				temperature: current.temperature,
				attribution: attribution
			)
		} catch {
			// Deliberately leaves `conditions` alone. Stale weather reads better
			// than the sky snapping to clear because the network blinked, and a
			// failed authorization throws the same way as a dropped connection.
			return
		}
	}

	private func loadAttribution() async throws -> WeatherAttributionInfo {
		let attribution = try await service.attribution

		return WeatherAttributionInfo(
			lightMarkURL: attribution.combinedMarkLightURL,
			darkMarkURL: attribution.combinedMarkDarkURL,
			legalPageURL: attribution.legalPageURL
		)
	}
}
