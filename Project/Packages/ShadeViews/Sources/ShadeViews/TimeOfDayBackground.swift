import SwiftUI
import Models

/// The sky behind the shadow, drawn as a vertical gradient between two moments
/// so the transition through dawn or dusk reads as a sweep rather than a wash.
public struct TimeOfDayBackground: View, Animatable {
	var topElevation: Double
	var bottomElevation: Double

	public init(top: SolarPosition, bottom: SolarPosition) {
		topElevation = top.elevation
		bottomElevation = bottom.elevation
	}

	/// `LinearGradient` isn't animatable, so interpolating it directly does
	/// nothing. Interpolating the two sun elevations instead — and deriving the
	/// colors from them each frame — gives an actual crossfade.
	public nonisolated var animatableData: AnimatablePair<Double, Double> {
		get { AnimatablePair(topElevation, bottomElevation) }
		set {
			topElevation = newValue.first
			bottomElevation = newValue.second
		}
	}

	public var body: some View {
		LinearGradient(
			colors: [
				SunIntensity.backgroundColor(forElevation: topElevation),
				SunIntensity.backgroundColor(forElevation: bottomElevation),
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
