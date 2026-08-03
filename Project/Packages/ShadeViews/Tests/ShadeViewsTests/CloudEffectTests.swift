import Testing
import SwiftUI
import Models
@testable import ShadeViews

struct CloudEffectTests {
	// MARK: Shadow softness

	/// A clear sky must render exactly as it did before cloud cover existed.
	@Test
	func clearSkyLeavesTheBlurUntouched() {
		#expect(ShadeSizeView.cloudBlurFactor(for: 0) == 0.01)
	}

	@Test
	func blurWidensWithCloud() {
		let steps = stride(from: 0.0, through: 1.0, by: 0.05).map(ShadeSizeView.cloudBlurFactor)

		#expect(zip(steps, steps.dropFirst()).allSatisfy { $1 > $0 })
	}

	@Test(arguments: [-1.0, 2.0])
	func blurIgnoresOutOfRangeCloudCover(cloudCover: Double) {
		let factor = ShadeSizeView.cloudBlurFactor(for: cloudCover)

		#expect(factor >= 0.01 && factor <= 0.1)
	}

	// MARK: Shadow weight

	@Test
	func clearSkyLeavesTheShadowAtFullWeight() {
		#expect(ShadeSizeView.cloudShadowWeight(for: 0) == 1)
	}

	@Test
	func shadowThinsWithCloud() {
		let steps = stride(from: 0.0, through: 1.0, by: 0.05).map(ShadeSizeView.cloudShadowWeight)

		#expect(zip(steps, steps.dropFirst()).allSatisfy { $1 < $0 })
	}

	/// Never to nothing: a shadow that vanishes entirely reads as night, which is
	/// the opposite of what an overcast midday should say.
	@Test
	func shadowSurvivesFullOvercast() {
		#expect(ShadeSizeView.cloudShadowWeight(for: 1) > 0.2)
	}

	// MARK: Sky

	@Test(arguments: [-20.0, -6.0, 0.0, 15.0, 60.0])
	func clearSkyColorIsUnchanged(elevation: Double) {
		let clear = SunIntensity.backgroundColor(forElevation: elevation)
		let explicitlyClear = SunIntensity.backgroundColor(forElevation: elevation, cloudCover: 0)

		#expect(clear.resolve(in: EnvironmentValues()) == explicitlyClear.resolve(in: EnvironmentValues()))
	}

	/// Overcast should read as flatter and dimmer, which is the whole point.
	@Test(arguments: [0.0, 15.0, 60.0])
	func overcastIsGreyerAndDarker(elevation: Double) {
		let clear = SunIntensity.clouded(components(at: elevation), by: 0)
		let overcast = SunIntensity.clouded(components(at: elevation), by: 1)

		#expect(spread(of: overcast) < spread(of: clear))
		#expect(brightness(of: overcast) < brightness(of: clear))
	}

	@Test
	func skyIsContinuousInCloudCover() {
		var previous: (red: Double, green: Double, blue: Double)?
		var largestStep = 0.0

		for step in 0...200 {
			let current = SunIntensity.clouded(components(at: 20), by: Double(step) / 200)

			if let previous {
				largestStep = max(largestStep, distance(previous, current))
			}
			previous = current
		}

		#expect(largestStep < 0.01)
	}

	// MARK: Contrast

	/// The whole point of the preference: whatever the sky is doing, the color
	/// published alongside it has to be readable against it.
	@Test(arguments: [-20.0, -6.0, -1.0, 0.0, 3.0, 15.0, 60.0])
	func contrastingColorStaysReadable(elevation: Double) {
		for cloudCover in [0.0, 0.5, 1.0] {
			let sky = SunIntensity.luminance(forElevation: elevation, cloudCover: cloudCover)
			let contrast = SunIntensity.contrastingColor(forLuminance: sky)
			let contrastLuminance = contrast == Color.white ? 1.0 : 0.0

			#expect(abs(contrastLuminance - sky) > 0.4)
		}
	}

	@Test
	func nightGetsWhiteAndMiddayGetsBlack() {
		#expect(SunIntensity.contrastingColor(forLuminance: SunIntensity.luminance(forElevation: -20)) == .white)
		#expect(SunIntensity.contrastingColor(forLuminance: SunIntensity.luminance(forElevation: 60)) == .black)
	}

	// MARK: Helpers

	private func components(at elevation: Double) -> (red: Double, green: Double, blue: Double) {
		// Reached through the public entry point, which is the only way in.
		let resolved = SunIntensity.backgroundColor(forElevation: elevation).resolve(in: EnvironmentValues())

		return (Double(resolved.red), Double(resolved.green), Double(resolved.blue))
	}

	/// Distance between the lightest and darkest channel — a stand-in for saturation.
	private func spread(of components: (red: Double, green: Double, blue: Double)) -> Double {
		let channels = [components.red, components.green, components.blue]

		return (channels.max() ?? 0) - (channels.min() ?? 0)
	}

	private func brightness(of components: (red: Double, green: Double, blue: Double)) -> Double {
		0.2126 * components.red + 0.7152 * components.green + 0.0722 * components.blue
	}

	private func distance(
		_ a: (red: Double, green: Double, blue: Double),
		_ b: (red: Double, green: Double, blue: Double)
	) -> Double {
		max(abs(a.red - b.red), abs(a.green - b.green), abs(a.blue - b.blue))
	}
}
