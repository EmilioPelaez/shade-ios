import Testing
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
}
