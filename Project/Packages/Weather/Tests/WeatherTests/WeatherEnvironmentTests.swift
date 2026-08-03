import Testing
import SwiftUI
@testable import Weather

@MainActor
struct WeatherEnvironmentTests {
	@Test
	func defaultsToNoWeather() {
		#expect(EnvironmentValues().weather == nil)
	}

	@Test
	func carriesInjectedConditions() {
		var values = EnvironmentValues()
		values.weather = WeatherConditions(cloudCover: 0.8)

		#expect(values.weather?.cloudCover == 0.8)
	}

	/// The visualization multiplies by this, so a value outside 0...1 would push
	/// opacities and blur radii out of range.
	@Test(arguments: [(-1.0, 0.0), (0.0, 0.0), (0.5, 0.5), (1.0, 1.0), (2.0, 1.0)])
	func clampsCloudCover(input: Double, expected: Double) {
		#expect(WeatherConditions(cloudCover: input).cloudCover == expected)
	}

	/// Calling a toggle with no provider above has to be safe — the screen fires
	/// these on appear, whether or not anyone is listening.
	@Test
	func defaultTogglesDoNothing() {
		EnvironmentValues().enableWeather()
		EnvironmentValues().disableWeather()
	}

	@Test
	func carriesInjectedToggles() {
		var enabled = false
		var values = EnvironmentValues()
		values.enableWeather = WeatherFetchToggle { enabled = true }

		values.enableWeather()

		#expect(enabled)
	}
}
