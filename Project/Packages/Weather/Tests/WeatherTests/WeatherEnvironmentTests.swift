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
		values.weather = WeatherConditions(cloudCover: 0.8, temperature: .init(value: 18, unit: .celsius))

		#expect(values.weather?.cloudCover == 0.8)
		#expect(values.weather?.temperature.value == 18)
	}

	/// WeatherKit answers in the location's units, so the unit has to survive the
	/// trip rather than being flattened to a number on the way in.
	@Test
	func keepsTemperatureUnit() {
		let conditions = WeatherConditions(cloudCover: 0, temperature: .init(value: 68, unit: .fahrenheit))

		#expect(conditions.temperature.unit == .fahrenheit)
		// Tolerance because the conversion is a lossy multiply, not because the
		// value is approximate: 68°F lands on 20.000000000000004°C.
		#expect(abs(conditions.temperature.converted(to: .celsius).value - 20) < 0.0001)
	}

	/// The visualization multiplies by this, so a value outside 0...1 would push
	/// opacities and blur radii out of range.
	@Test(arguments: [(-1.0, 0.0), (0.0, 0.0), (0.5, 0.5), (1.0, 1.0), (2.0, 1.0)])
	func clampsCloudCover(input: Double, expected: Double) {
		let conditions = WeatherConditions(cloudCover: input, temperature: .init(value: 18, unit: .celsius))

		#expect(conditions.cloudCover == expected)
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
