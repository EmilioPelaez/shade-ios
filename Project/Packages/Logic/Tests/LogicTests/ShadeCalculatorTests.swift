import Testing
import Foundation
import CoreLocation
import Logic

struct ShadeCalculatorTests {
	/// A known solar position, taken from the NOAA Solar Calculator algorithm.
	/// Dates are UTC so the expectation is independent of the host time zone.
	struct ReferenceCase: Sendable, CustomStringConvertible {
		let name: String
		let latitude: Double
		let longitude: Double
		let utc: DateComponents
		let elevation: Double
		let azimuth: Double

		var description: String { name }
	}

	/// The calculator agrees with NOAA to well under a hundredth of a degree, so
	/// a 0.05 degree tolerance still catches any regression in the underlying
	/// astronomy while tolerating floating point noise.
	static let tolerance = 0.05

	static let referenceCases: [ReferenceCase] = [
		ReferenceCase(
			name: "San Francisco, summer solstice noon",
			latitude: 37.7749, longitude: -122.4194,
			utc: components(2024, 6, 21, 19, 0),
			elevation: 69.016, azimuth: 127.986
		),
		ReferenceCase(
			name: "San Francisco, summer solstice sunrise",
			latitude: 37.7749, longitude: -122.4194,
			utc: components(2024, 6, 21, 12, 30),
			elevation: -3.867, azimuth: 56.169
		),
		ReferenceCase(
			name: "New York, spring equinox afternoon",
			latitude: 40.7128, longitude: -74.0060,
			utc: components(2024, 3, 21, 18, 30),
			elevation: 45.340, azimuth: 211.838
		),
		ReferenceCase(
			name: "London, winter solstice noon",
			latitude: 51.5074, longitude: -0.1278,
			utc: components(2024, 12, 21, 12, 0),
			elevation: 15.054, azimuth: 180.277
		),
	]

	@Test(arguments: referenceCases)
	func matchesReferencePosition(reference: ReferenceCase) throws {
		let date = try #require(Self.calendar.date(from: reference.utc))
		let coordinate = CLLocationCoordinate2D(
			latitude: reference.latitude,
			longitude: reference.longitude
		)

		let position = ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)

		#expect(abs(position.elevation - reference.elevation) < Self.tolerance)
		#expect(abs(position.azimuth - reference.azimuth) < Self.tolerance)
	}

	/// The result depends only on the instant, never on the host time zone, so the
	/// same instant expressed in different zones must agree. This is what the old
	/// `secondsFromGMT()` conversion got wrong for dates in another DST period.
	@Test(arguments: ["UTC", "Europe/Madrid", "America/Los_Angeles", "Asia/Tokyo"])
	func isIndependentOfHostTimeZone(identifier: String) throws {
		let coordinate = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)
		// A January instant, so zones observing DST are on their other offset.
		let instant = try #require(Self.calendar.date(from: Self.components(2024, 1, 15, 12, 0)))

		var zoned = Calendar(identifier: .gregorian)
		zoned.timeZone = try #require(TimeZone(identifier: identifier))
		let sameInstant = try #require(
			zoned.date(from: zoned.dateComponents(
				[.year, .month, .day, .hour, .minute, .second, .timeZone], from: instant
			))
		)

		let expected = ShadeCalculator.calculateSolarPosition(location: coordinate, date: instant)
		let actual = ShadeCalculator.calculateSolarPosition(location: coordinate, date: sameInstant)

		#expect(abs(actual.elevation - expected.elevation) < 0.000_1)
		#expect(abs(actual.azimuth - expected.azimuth) < 0.000_1)
	}

	@Test
	func elevationAndAzimuthStayInRange() throws {
		let coordinate = CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)
		let start = try #require(Self.calendar.date(from: Self.components(2024, 3, 21, 0, 0)))

		// Every ten minutes across a full day.
		for step in 0..<144 {
			let date = start.addingTimeInterval(TimeInterval(step * 600))
			let position = ShadeCalculator.calculateSolarPosition(location: coordinate, date: date)

			#expect(position.elevation >= -90 && position.elevation <= 90)
			#expect(position.azimuth >= 0 && position.azimuth < 360)
		}
	}

	static let calendar: Calendar = {
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = .gmt
		return calendar
	}()

	static func components(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> DateComponents {
		DateComponents(
			timeZone: .gmt,
			year: year, month: month, day: day,
			hour: hour, minute: minute, second: 0
		)
	}
}
