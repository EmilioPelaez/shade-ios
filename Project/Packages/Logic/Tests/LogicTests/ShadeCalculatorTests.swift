import XCTest
import CoreLocation
import Logic

final class ShadeCalculatorTests: XCTestCase {
	func testSolarPositionAtNoon() {
		// Test with San Francisco at noon on summer solstice
		let location = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)

		// June 21, 2024 at 12:00 PM Pacific Time
		var components = DateComponents()
		components.year = 2024
		components.month = 6
		components.day = 21
		components.hour = 12
		components.minute = 0
		components.second = 0
		components.timeZone = TimeZone(abbreviation: "PDT")

		let calendar = Calendar(identifier: .gregorian)
		guard let date = calendar.date(from: components) else {
			XCTFail("Failed to create date")
			return
		}

		let position = ShadeCalculator.calculateSolarPosition(location: location, date: date)

		// At noon on summer solstice in SF, sun should be relatively high
		XCTAssertGreaterThan(position.elevation, 50, "Sun should be above 50 degrees at noon in summer")
		XCTAssertLessThan(position.elevation, 90, "Sun should be below 90 degrees (zenith)")

		// Azimuth should be close to south (180 degrees)
		XCTAssertGreaterThan(position.azimuth, 120, "Azimuth should be in south direction")
		XCTAssertLessThan(position.azimuth, 240, "Azimuth should be in south direction")
	}

	func testSolarPositionAtSunrise() {
		// Test with location at sunrise
		let location = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)

		// June 21, 2024 at 5:30 AM Pacific Time (around sunrise)
		var components = DateComponents()
		components.year = 2024
		components.month = 6
		components.day = 21
		components.hour = 5
		components.minute = 30
		components.second = 0
		components.timeZone = TimeZone(abbreviation: "PDT")

		let calendar = Calendar(identifier: .gregorian)
		guard let date = calendar.date(from: components) else {
			XCTFail("Failed to create date")
			return
		}

		let position = ShadeCalculator.calculateSolarPosition(location: location, date: date)

		// At sunrise, elevation should be near 0
		XCTAssertLessThan(position.elevation, 15, "Sun should be near horizon at sunrise")

		// Azimuth should be east (90 degrees)
		XCTAssertGreaterThan(position.azimuth, 45, "Azimuth should be in east direction")
		XCTAssertLessThan(position.azimuth, 135, "Azimuth should be in east direction")
	}

	func testSolarPositionValidRange() {
		// Test that results are within valid ranges
		let location = CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)

		var components = DateComponents()
		components.year = 2024
		components.month = 3
		components.day = 21
		components.hour = 14
		components.minute = 30
		components.second = 0
		components.timeZone = TimeZone(abbreviation: "EDT")

		let calendar = Calendar(identifier: .gregorian)
		guard let date = calendar.date(from: components) else {
			XCTFail("Failed to create date")
			return
		}

		let position = ShadeCalculator.calculateSolarPosition(location: location, date: date)

		// Elevation should be between -90 and 90
		XCTAssertGreaterThanOrEqual(position.elevation, -90, "Elevation should not be less than -90")
		XCTAssertLessThanOrEqual(position.elevation, 90, "Elevation should not be greater than 90")

		// Azimuth should be between 0 and 360
		XCTAssertGreaterThanOrEqual(position.azimuth, 0, "Azimuth should not be negative")
		XCTAssertLessThan(position.azimuth, 360, "Azimuth should be less than 360")
	}
}
