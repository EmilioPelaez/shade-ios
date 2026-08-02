import SwiftUI
import Models

public struct SunIntensity {
	/// A background color pinned to a solar elevation, in degrees. Colors between
	/// two stops are interpolated, so the sequence is continuous by construction
	/// and the sky never snaps from one band to the next.
	struct Stop {
		let elevation: Double
		let red: Double
		let green: Double
		let blue: Double
	}

	/// Ordered by elevation. Night through astronomical twilight, into the warm
	/// tones around the horizon, then washing out towards a pale midday sky.
	static let stops: [Stop] = [
		Stop(elevation: -18, red: 0.05, green: 0.05, blue: 0.12),
		Stop(elevation: -12, red: 0.09, green: 0.09, blue: 0.20),
		Stop(elevation: -6, red: 0.20, green: 0.16, blue: 0.32),
		Stop(elevation: -3, red: 0.45, green: 0.28, blue: 0.38),
		Stop(elevation: 0, red: 0.95, green: 0.55, blue: 0.32),
		Stop(elevation: 6, red: 0.98, green: 0.72, blue: 0.45),
		Stop(elevation: 15, red: 1.00, green: 0.85, blue: 0.58),
		Stop(elevation: 30, red: 1.00, green: 0.92, blue: 0.68),
		Stop(elevation: 45, red: 1.00, green: 0.96, blue: 0.76),
		Stop(elevation: 65, red: 1.00, green: 0.98, blue: 0.82),
	]

	public static func backgroundColor(for solarPosition: SolarPosition) -> Color {
		backgroundColor(forElevation: solarPosition.elevation)
	}

	/// Elevation is the only input, so callers that interpolate — see
	/// `TimeOfDayBackground` — can animate the angle and recompute the color.
	public static func backgroundColor(forElevation elevation: Double) -> Color {
		let components = components(forElevation: elevation)

		return Color(red: components.red, green: components.green, blue: components.blue)
	}

	private static func components(forElevation elevation: Double) -> (red: Double, green: Double, blue: Double) {
		guard let upperIndex = stops.firstIndex(where: { elevation < $0.elevation }) else {
			return components(of: stops[stops.count - 1])
		}
		guard upperIndex > 0 else {
			return components(of: stops[0])
		}

		let lower = stops[upperIndex - 1]
		let upper = stops[upperIndex]
		let factor = (elevation - lower.elevation) / (upper.elevation - lower.elevation)

		return (
			red: lower.red + (upper.red - lower.red) * factor,
			green: lower.green + (upper.green - lower.green) * factor,
			blue: lower.blue + (upper.blue - lower.blue) * factor
		)
	}

	private static func components(of stop: Stop) -> (red: Double, green: Double, blue: Double) {
		(red: stop.red, green: stop.green, blue: stop.blue)
	}
}
