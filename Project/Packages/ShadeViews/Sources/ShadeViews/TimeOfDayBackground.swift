import SwiftUI
import Models

/// The sky behind the shadow, drawn as a vertical gradient between two moments
/// so the transition through dawn or dusk reads as a sweep rather than a wash.
public struct TimeOfDayBackground: View {
	let top: SolarPosition
	let bottom: SolarPosition

	public init(top: SolarPosition, bottom: SolarPosition) {
		self.top = top
		self.bottom = bottom
	}

	public var body: some View {
		LinearGradient(
			colors: [
				SunIntensity.backgroundColor(for: top),
				SunIntensity.backgroundColor(for: bottom),
			],
			startPoint: .top,
			endPoint: .bottom
		)
		.ignoresSafeArea()
	}
}

#Preview("Sunrise") {
	TimeOfDayBackground(
		top: SolarPosition(elevation: -6, azimuth: 80),
		bottom: SolarPosition(elevation: 3, azimuth: 85)
	)
}

#Preview("Midday") {
	TimeOfDayBackground(
		top: SolarPosition(elevation: 58, azimuth: 170),
		bottom: SolarPosition(elevation: 62, azimuth: 190)
	)
}

#Preview("Sunset") {
	TimeOfDayBackground(
		top: SolarPosition(elevation: 4, azimuth: 275),
		bottom: SolarPosition(elevation: -5, azimuth: 280)
	)
}

#Preview("Night") {
	TimeOfDayBackground(
		top: SolarPosition(elevation: -28, azimuth: 0),
		bottom: SolarPosition(elevation: -32, azimuth: 10)
	)
}
