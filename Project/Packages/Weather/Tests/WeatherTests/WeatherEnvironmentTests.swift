import Testing
import SwiftUI
import Models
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
		values.weather = WeatherConditions(cloudCover: 0.8, temperature: .init(value: 18, unit: .celsius))

		#expect(values.weather?.cloudCover == 0.8)
		#expect(values.weather?.temperature.value == 18)
	}

	@Test
	func keepsTemperatureUnit() {
		let conditions = WeatherConditions(cloudCover: 0, temperature: .init(value: 68, unit: .fahrenheit))

		#expect(conditions.temperature.unit == .fahrenheit)
		// Tolerance because the conversion is a lossy multiply: 68°F lands on
		// 20.000000000000004°C.
		#expect(abs(conditions.temperature.converted(to: .celsius).value - 20) < 0.0001)
	}

	@Test(arguments: [(-1.0, 0.0), (0.0, 0.0), (0.5, 0.5), (1.0, 1.0), (2.0, 1.0)])
	func clampsCloudCover(input: Double, expected: Double) {
		let conditions = WeatherConditions(cloudCover: input, temperature: .init(value: 18, unit: .celsius))

		#expect(conditions.cloudCover == expected)
	}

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
