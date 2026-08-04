import SwiftUI
import Models

public enum SunIntensity {
	struct Stop {
		let elevation: Double
		let red: Double
		let green: Double
		let blue: Double
	}

	/// Ordered by elevation, which the interpolation in `components` relies on.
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

	private static let cloudDesaturation = 0.85
	private static let cloudDarkening = 0.25

	public static func backgroundColor(for solarPosition: SolarPosition, cloudCover: Double = 0) -> Color {
		backgroundColor(forElevation: solarPosition.elevation, cloudCover: cloudCover)
	}

	public static func backgroundColor(forElevation elevation: Double, cloudCover: Double = 0) -> Color {
		let components = clouded(components(forElevation: elevation), by: cloudCover)

		return Color(red: components.red, green: components.green, blue: components.blue)
	}

	public nonisolated static func luminance(forElevation elevation: Double, cloudCover: Double = 0) -> Double {
		let components = clouded(components(forElevation: elevation), by: cloudCover)

		return luminance(of: components)
	}

	public nonisolated static func contrastingColor(forLuminance luminance: Double) -> Color {
		isDark(forLuminance: luminance) ? .white : .black
	}

	public nonisolated static func isDark(forLuminance luminance: Double) -> Bool {
		luminance < 0.5
	}

	nonisolated private static func luminance(of components: (red: Double, green: Double, blue: Double)) -> Double {
		0.2126 * components.red + 0.7152 * components.green + 0.0722 * components.blue
	}

	nonisolated static func clouded(
		_ components: (red: Double, green: Double, blue: Double),
		by cloudCover: Double
	) -> (red: Double, green: Double, blue: Double) {
		let cover = min(max(cloudCover, 0), 1)
		guard cover > 0 else { return components }

		let grey = luminance(of: components)
		let mix = cover * cloudDesaturation
		let dim = 1 - cover * cloudDarkening

		return (
			red: (components.red + (grey - components.red) * mix) * dim,
			green: (components.green + (grey - components.green) * mix) * dim,
			blue: (components.blue + (grey - components.blue) * mix) * dim
		)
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
