public struct SolarPosition {
	public let elevation: Double
	public let azimuth: Double

	public init(elevation: Double, azimuth: Double) {
		self.elevation = elevation
		self.azimuth = azimuth
	}
}

extension SolarPosition: Equatable {}
