import Foundation

/// A value type rather than WeatherKit's own `CurrentWeather`, which has no
/// public initializer — vending that directly would make previews and tests
/// impossible to write, and would pull WeatherKit into every consumer.
public struct WeatherConditions: Sendable, Equatable {
	/// 0 for clear, 1 for overcast.
	public let cloudCover: Double
	/// Kept as a `Measurement` rather than a bare number so the unit travels with
	/// it and formatting can localize — WeatherKit answers in the location's
	/// units, not the reader's.
	public let temperature: Measurement<UnitTemperature>
	/// Absent until the attribution request resolves; the indicator stays hidden
	/// until it does, since showing WeatherKit data without it isn't permitted.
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
