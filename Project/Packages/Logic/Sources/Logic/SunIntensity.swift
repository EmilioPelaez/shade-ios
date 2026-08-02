import SwiftUI
import Models

public struct SunIntensity {
	public static func backgroundColor(for solarPosition: SolarPosition) -> Color {
		let elevation = solarPosition.elevation

		if elevation < 0 {
			// Night/below horizon: dark blue
			return Color(red: 0.1, green: 0.1, blue: 0.2)
		} else if elevation < 15 {
			// Dawn/dusk: orange/red tones
			let factor = elevation / 15
			return Color(
				red: 0.95 + (factor * 0.05),
				green: 0.7 + (factor * 0.15),
				blue: 0.3 + (factor * 0.3)
			)
		} else if elevation < 45 {
			// Morning/afternoon: warm yellow
			let factor = (elevation - 15) / 30
			return Color(
				red: 1.0,
				green: 0.9 + (factor * 0.1),
				blue: 0.6 - (factor * 0.2)
			)
		} else {
			// Peak sun: bright yellow
			return Color(red: 1.0, green: 0.98, blue: 0.8)
		}
	}
}
