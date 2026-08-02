import Testing
import SwiftUI
import Models
@testable import ShadeViews

struct SunIntensityTests {
	@Test
	func stopsAreOrderedByAscendingElevation() {
		let elevations = SunIntensity.stops.map(\.elevation)

		#expect(elevations == elevations.sorted())
		#expect(Set(elevations).count == elevations.count)
	}

	/// The whole point of the stop table: no visible banding anywhere in the range.
	/// The previous implementation jumped by 0.85 in one channel at the horizon.
	@Test
	func colorIsContinuousAcrossTheFullRange() {
		var previous: Color.Resolved?
		var largestStep = 0.0

		for step in 0...11_500 {
			let elevation = -25.0 + Double(step) * 0.01
			let resolved = components(at: elevation)

			if let previous {
				largestStep = max(largestStep, distance(previous, resolved))
			}
			previous = resolved
		}

		#expect(largestStep < 0.01)
	}

	@Test(arguments: [-90.0, -30.0, -25.0])
	func clampsBelowTheDarkestStop(elevation: Double) {
		let darkest = SunIntensity.stops[0]

		#expect(distance(components(at: elevation), resolved(darkest)) < 0.001)
	}

	@Test(arguments: [70.0, 85.0, 90.0])
	func clampsAboveTheBrightestStop(elevation: Double) {
		let brightest = SunIntensity.stops[SunIntensity.stops.count - 1]

		#expect(distance(components(at: elevation), resolved(brightest)) < 0.001)
	}

	/// Each stop should be reproduced exactly at its own elevation.
	@Test
	func interpolationPassesThroughEveryStop() {
		for stop in SunIntensity.stops {
			#expect(distance(components(at: stop.elevation), resolved(stop)) < 0.001)
		}
	}

	/// Above the horizon a higher sun reads as a paler sky, so blue never decreases.
	/// The old implementation dipped to 0.4 at 45 degrees before jumping to 0.8.
	///
	/// This holds only in daylight: below the horizon the palette passes through a
	/// blue-heavy twilight purple on its way to saturated sunrise orange, so blue
	/// deliberately falls approaching zero elevation.
	@Test
	func blueIncreasesMonotonicallyAboveTheHorizon() {
		var previous = -Double.infinity

		for step in 0...900 {
			let blue = Double(components(at: Double(step) * 0.1).blue)
			#expect(blue >= previous - 0.000_1)
			previous = blue
		}
	}

	private func components(at elevation: Double) -> Color.Resolved {
		SunIntensity.backgroundColor(for: SolarPosition(elevation: elevation, azimuth: 0))
			.resolve(in: EnvironmentValues())
	}

	private func resolved(_ stop: SunIntensity.Stop) -> Color.Resolved {
		Color(red: stop.red, green: stop.green, blue: stop.blue).resolve(in: EnvironmentValues())
	}

	private func distance(_ a: Color.Resolved, _ b: Color.Resolved) -> Double {
		max(
			abs(Double(a.red - b.red)),
			abs(Double(a.green - b.green)),
			abs(Double(a.blue - b.blue))
		)
	}
}
