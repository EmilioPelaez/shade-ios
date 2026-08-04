import Testing
import SwiftUI
@testable import Middleware

struct ContrastingSchemeTests {
	@Test(arguments: [0.0, 0.2, 0.49])
	func darkBackgroundsGetTheDarkScheme(luminance: Double) {
		#expect(ColorScheme.contrasting(forLuminance: luminance) == .dark)
	}

	@Test(arguments: [0.5, 0.8, 1.0])
	func lightBackgroundsGetTheLightScheme(luminance: Double) {
		#expect(ColorScheme.contrasting(forLuminance: luminance) == .light)
	}

	@Test
	func contrastingColorOpposesTheScheme() {
		#expect(ColorScheme.dark.contrastingColor == .white)
		#expect(ColorScheme.light.contrastingColor == .black)
	}

	@Test(arguments: [0.0, 0.25, 0.49, 0.5, 0.75, 1.0])
	func contrastingColorStaysReadable(luminance: Double) {
		let contrast = ColorScheme.contrasting(forLuminance: luminance).contrastingColor
		let contrastLuminance = contrast == Color.white ? 1.0 : 0.0

		#expect(abs(contrastLuminance - luminance) > 0.4)
	}

	@Test
	func defaultsToTheLightScheme() {
		#expect(ContrastingSchemePreferenceKey.defaultValue == .light)
	}

	@Test
	func lastValueWins() {
		var value = ColorScheme.light

		ContrastingSchemePreferenceKey.reduce(value: &value) { .dark }

		#expect(value == .dark)
	}
}
