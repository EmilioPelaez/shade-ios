import CoreLocation
import Foundation
import Models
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
	private var inFlight: Task<Void, Never>?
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
			// Deliberately leaves `conditions` alone, so a dropped connection doesn't
			// snap the sky to clear.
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
