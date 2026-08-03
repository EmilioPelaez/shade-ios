import SwiftUI

struct WeatherEnvironmentKey: EnvironmentKey {
	static let defaultValue: WeatherConditions? = nil
}

public extension EnvironmentValues {
	var weather: WeatherConditions? {
		get { self[WeatherEnvironmentKey.self] }
		set { self[WeatherEnvironmentKey.self] = newValue }
	}
}
