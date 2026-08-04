import SwiftUI
import Logic
import Middleware
import Models

public struct TimeOfDayBackground: View, Animatable {
	var topElevation: Double
	var bottomElevation: Double
	var cloudCover: Double

	public init(top: SolarPosition, bottom: SolarPosition, cloudCover: Double = 0) {
		topElevation = top.elevation
		bottomElevation = bottom.elevation
		self.cloudCover = cloudCover
	}

	public nonisolated var animatableData: AnimatablePair<AnimatablePair<Double, Double>, Double> {
		get { AnimatablePair(AnimatablePair(topElevation, bottomElevation), cloudCover) }
		set {
			topElevation = newValue.first.first
			bottomElevation = newValue.first.second
			cloudCover = newValue.second
		}
	}

	/// Averaged across the gradient, so chrome drawn anywhere over the sky gets a
	/// single answer.
	var luminance: Double {
		[topElevation, bottomElevation]
			.map { SunIntensity.luminance(forElevation: $0, cloudCover: cloudCover) }
			.reduce(0, +) / 2
	}

	public var body: some View {
		LinearGradient(
			colors: [
				SunIntensity.backgroundColor(forElevation: topElevation, cloudCover: cloudCover),
				SunIntensity.backgroundColor(forElevation: bottomElevation, cloudCover: cloudCover),
			],
			startPoint: .top,
			endPoint: .bottom
		)
		.contrastingScheme(forLuminance: luminance)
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

#Preview("Overcast midday") {
	TimeOfDayBackground(
		top: SolarPosition(elevation: 58, azimuth: 170),
		bottom: SolarPosition(elevation: 62, azimuth: 190),
		cloudCover: 1
	)
}
