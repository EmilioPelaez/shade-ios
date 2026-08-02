import Testing
import Foundation
import Models

struct ShadeSizeTests {
	/// The shadow of a 1m post falls opposite the sun, so its compass direction is
	/// the sun's azimuth turned 180 degrees.
	struct DirectionCase: Sendable, CustomStringConvertible {
		let name: String
		let azimuth: Double
		let expectedNorthing: FloatingPointSign?
		let expectedEasting: FloatingPointSign?

		var description: String { name }
	}

	static let directionCases: [DirectionCase] = [
		DirectionCase(name: "sun north, shadow south", azimuth: 0, expectedNorthing: .minus, expectedEasting: nil),
		DirectionCase(name: "sun east, shadow west", azimuth: 90, expectedNorthing: nil, expectedEasting: .minus),
		DirectionCase(name: "sun south, shadow north", azimuth: 180, expectedNorthing: .plus, expectedEasting: nil),
		DirectionCase(name: "sun west, shadow east", azimuth: 270, expectedNorthing: nil, expectedEasting: .plus),
	]

	@Test(arguments: directionCases)
	func shadowFallsOppositeTheSun(direction: DirectionCase) {
		let position = SolarPosition(elevation: 45, azimuth: direction.azimuth)
		let size = ShadeSize.calculate(from: position)

		expect(size.northing, hasSign: direction.expectedNorthing)
		expect(size.easting, hasSign: direction.expectedEasting)
	}

	@Test
	func shadowIsShortWhenSunIsHigh() {
		let size = ShadeSize.calculate(from: SolarPosition(elevation: 85, azimuth: 180))

		#expect(abs(size.northing) < 0.3)
		#expect(abs(size.easting) < 0.1)
	}

	@Test
	func shadowIsLongWhenSunIsNearTheHorizon() {
		let size = ShadeSize.calculate(from: SolarPosition(elevation: 0.1, azimuth: 90))

		#expect(abs(size.easting) > 50)
	}

	/// At 45 degrees the shadow is exactly as long as the post is tall.
	@Test
	func shadowMatchesPostHeightAtFortyFiveDegrees() {
		let size = ShadeSize.calculate(from: SolarPosition(elevation: 45, azimuth: 180))

		#expect(abs(hypot(size.northing, size.easting) - 1.0) < 0.000_1)
	}

	@Test(arguments: [-30.0, -0.1, 0.0])
	func thereIsNoShadowBelowTheHorizon(elevation: Double) {
		let size = ShadeSize.calculate(from: SolarPosition(elevation: elevation, azimuth: 0))

		#expect(size.northing == 0)
		#expect(size.easting == 0)
	}

	/// `nil` means the component should be negligible rather than signed.
	private func expect(_ value: Double, hasSign sign: FloatingPointSign?) {
		switch sign {
		case .plus: #expect(value > 0)
		case .minus: #expect(value < 0)
		case nil: #expect(abs(value) < 0.1)
		}
	}
}
