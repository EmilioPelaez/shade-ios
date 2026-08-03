/// The weather, reduced to what the visualization actually uses.
///
/// A value type rather than WeatherKit's own `CurrentWeather`, which has no
/// public initializer — vending that directly would make previews and tests
/// impossible to write, and would pull WeatherKit into every consumer.
public struct WeatherConditions: Sendable, Equatable {
	/// Fraction of the sky covered, 0 for clear and 1 for overcast.
	public let cloudCover: Double
	/// Absent until the attribution request resolves; the indicator stays hidden
	/// until it does, since showing WeatherKit data without it isn't permitted.
	public let attribution: WeatherAttributionInfo?

	public init(cloudCover: Double, attribution: WeatherAttributionInfo? = nil) {
		self.cloudCover = min(max(cloudCover, 0), 1)
		self.attribution = attribution
	}
}
