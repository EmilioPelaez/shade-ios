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
}
