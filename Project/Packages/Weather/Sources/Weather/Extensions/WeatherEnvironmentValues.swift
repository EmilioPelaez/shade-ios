import SwiftUI
import Models

struct WeatherEnvironmentKey: EnvironmentKey {
	static let defaultValue: WeatherConditions? = nil
}

struct EnableWeatherEnvironmentKey: EnvironmentKey {
	static let defaultValue = WeatherFetchToggle()
}

struct DisableWeatherEnvironmentKey: EnvironmentKey {
	static let defaultValue = WeatherFetchToggle()
}

public extension EnvironmentValues {
	var weather: WeatherConditions? {
		get { self[WeatherEnvironmentKey.self] }
		set { self[WeatherEnvironmentKey.self] = newValue }
	}

	var enableWeather: WeatherFetchToggle {
		get { self[EnableWeatherEnvironmentKey.self] }
		set { self[EnableWeatherEnvironmentKey.self] = newValue }
	}

	var disableWeather: WeatherFetchToggle {
		get { self[DisableWeatherEnvironmentKey.self] }
		set { self[DisableWeatherEnvironmentKey.self] = newValue }
	}
}
