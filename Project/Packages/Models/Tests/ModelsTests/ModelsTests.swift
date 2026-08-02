import XCTest
import Models

final class ModelsTests: XCTestCase {
	func testExample() {
		XCTAssertTrue(true)
	}
}

final class ShadeSizeTests: XCTestCase {
	func testShadeSizeWithSunAtNoon() {
		// Sun directly overhead (90 degrees elevation, 180 degrees azimuth = due south)
		let solarPosition = SolarPosition(elevation: 85, azimuth: 180)
		let shadeSize = ShadeSize.calculate(from: solarPosition)

		// At high elevation, shadow should be very short
		XCTAssertLessThan(abs(shadeSize.northing), 0.3, "Shadow should be short at high elevation")
		XCTAssertLessThan(abs(shadeSize.easting), 0.1, "East-west shadow should be near zero when sun is due south")
	}

	func testShadeSizeWithSunAtHorizon() {
		// Sun at horizon (0 degrees elevation)
		let solarPosition = SolarPosition(elevation: 0.1, azimuth: 90)
		let shadeSize = ShadeSize.calculate(from: solarPosition)

		// At horizon, shadow should be very long
		XCTAssertGreaterThan(abs(shadeSize.easting), 50, "Shadow should be very long at horizon")
	}

	func testShadeSizeWithSunBelowHorizon() {
		// Sun below horizon (negative elevation)
		let solarPosition = SolarPosition(elevation: -30, azimuth: 0)
		let shadeSize = ShadeSize.calculate(from: solarPosition)

		// Below horizon, no shadow
		XCTAssertEqual(shadeSize.northing, 0, "No shadow when sun is below horizon")
		XCTAssertEqual(shadeSize.easting, 0, "No shadow when sun is below horizon")
	}

	func testShadeSizeDirections() {
		// Sun to the north (azimuth 0), at 45 degrees elevation
		let sunNorth = SolarPosition(elevation: 45, azimuth: 0)
		let shadeNorth = ShadeSize.calculate(from: sunNorth)
		// Shadow should point south (negative north-south)
		XCTAssertLessThan(shadeNorth.northing, 0, "Shadow should point south when sun is north")
		XCTAssertLessThan(abs(shadeNorth.easting), 0.1, "East-west should be near zero")

		// Sun to the east (azimuth 90), at 45 degrees elevation
		let sunEast = SolarPosition(elevation: 45, azimuth: 90)
		let shadeEast = ShadeSize.calculate(from: sunEast)
		// Shadow should point west (negative east-west)
		XCTAssertLessThan(shadeEast.easting, 0, "Shadow should point west when sun is east")
		XCTAssertLessThan(abs(shadeEast.northing), 0.1, "North-south should be near zero")

		// Sun to the south (azimuth 180), at 45 degrees elevation
		let sunSouth = SolarPosition(elevation: 45, azimuth: 180)
		let shadeSouth = ShadeSize.calculate(from: sunSouth)
		// Shadow should point north (positive north-south)
		XCTAssertGreaterThan(shadeSouth.northing, 0, "Shadow should point north when sun is south")

		// Sun to the west (azimuth 270), at 45 degrees elevation
		let sunWest = SolarPosition(elevation: 45, azimuth: 270)
		let shadeWest = ShadeSize.calculate(from: sunWest)
		// Shadow should point east (positive east-west)
		XCTAssertGreaterThan(shadeWest.easting, 0, "Shadow should point east when sun is west")
	}
}
