import Testing
import CoreLocation
import Foundation
@testable import Weather

struct WeatherRefreshPolicyTests {
	static let policy = WeatherRefreshPolicy()
	static let london = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)
	static let now = Date(timeIntervalSince1970: 1_800_000_000)

	@Test
	func alwaysRefreshesWhenNothingHasBeenFetched() {
		#expect(Self.policy.shouldRefresh(
			lastFetch: nil,
			lastCoordinate: nil,
			now: Self.now,
			coordinate: Self.london
		))
	}

	/// The screen re-evaluates once a second; without this the app would issue
	/// roughly 86,400 requests a day against a 500,000 a month allowance.
	@Test(arguments: [1.0, 60.0, 300.0, 840.0])
	func refusesSoonAfterAFetch(elapsed: TimeInterval) {
		#expect(!Self.policy.shouldRefresh(
			lastFetch: Self.now - elapsed,
			lastCoordinate: Self.london,
			now: Self.now,
			coordinate: Self.london
		))
	}

	@Test(arguments: [900.0, 960.0, 3600.0])
	func refreshesOnceTheIntervalHasPassed(elapsed: TimeInterval) {
		#expect(Self.policy.shouldRefresh(
			lastFetch: Self.now - elapsed,
			lastCoordinate: Self.london,
			now: Self.now,
			coordinate: Self.london
		))
	}

	/// Moving far enough matters more than elapsed time — the weather where you
	/// are now is not the weather where you were.
	@Test
	func refreshesAfterALongMoveRegardlessOfTime() {
		let paris = CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522)

		#expect(Self.policy.shouldRefresh(
			lastFetch: Self.now - 1,
			lastCoordinate: Self.london,
			now: Self.now,
			coordinate: paris
		))
	}

	@Test
	func ignoresASmallDrift() {
		// Roughly 500 metres north, well inside the threshold.
		let drifted = CLLocationCoordinate2D(
			latitude: Self.london.latitude + 0.0045,
			longitude: Self.london.longitude
		)

		#expect(!Self.policy.shouldRefresh(
			lastFetch: Self.now - 1,
			lastCoordinate: Self.london,
			now: Self.now,
			coordinate: drifted
		))
	}
}
