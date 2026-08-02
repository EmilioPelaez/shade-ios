import Foundation

public struct ShadeSize: Sendable {
	public let northing: Double
	public let easting: Double

	public init(northing: Double, easting: Double) {
		self.northing = northing
		self.easting = easting
	}

	public static func calculate(from solarPosition: SolarPosition) -> ShadeSize {
		let elevationRadians = solarPosition.elevation * .pi / 180.0
		let azimuthRadians = solarPosition.azimuth * .pi / 180.0

		// For a 1m vertical post, shadow length = 1 / tan(elevation)
		// If elevation is 0 or negative (sun below horizon), no shadow length
		guard elevationRadians > 0 else {
			return ShadeSize(northing: 0, easting: 0)
		}

		let shadowLength = 1.0 / tan(elevationRadians)

		// Shadow points in opposite direction from sun
		// Northing: positive = north, negative = south
		// Easting: positive = east, negative = west
		let northing = -shadowLength * cos(azimuthRadians)
		let easting = -shadowLength * sin(azimuthRadians)

		return ShadeSize(
			northing: northing,
			easting: easting
		)
	}
}
