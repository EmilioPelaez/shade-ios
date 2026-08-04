import Foundation
import Models

public struct WeatherConditions: Sendable, Equatable {
	public let cloudCover: Double
	public let temperature: Measurement<UnitTemperature>
	public let attribution: WeatherAttributionInfo?

	public init(
		cloudCover: Double,
		temperature: Measurement<UnitTemperature>,
		attribution: WeatherAttributionInfo? = nil
	) {
		self.cloudCover = min(max(cloudCover, 0), 1)
		self.temperature = temperature
		self.attribution = attribution
	}
}
