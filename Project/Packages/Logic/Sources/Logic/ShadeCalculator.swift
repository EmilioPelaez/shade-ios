import Foundation
import CoreLocation
import Models

public struct ShadeCalculator {
	public static func calculateSolarPosition(
		location: CLLocationCoordinate2D,
		date: Date
	) -> SolarPosition {
		let calendar = Calendar(identifier: .gregorian)
		let components = calendar.dateComponents([.timeZone], from: date)

		guard let timeZone = components.timeZone else {
			return SolarPosition(elevation: 0, azimuth: 0)
		}

		// Convert to UTC
		let utcDate = date.addingTimeInterval(TimeInterval(-timeZone.secondsFromGMT()))
		let utcComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: utcDate)

		guard let utcYear = utcComponents.year,
			  let utcMonth = utcComponents.month,
			  let utcDay = utcComponents.day,
			  let utcHour = utcComponents.hour,
			  let utcMinute = utcComponents.minute,
			  let utcSecond = utcComponents.second else {
			return SolarPosition(elevation: 0, azimuth: 0)
		}

		// Calculate Julian Day Number
		let jdn = julianDayNumber(year: utcYear, month: utcMonth, day: utcDay)
		let jd = jdn + Double(utcHour - 12) / 24.0 + Double(utcMinute) / 1440.0 + Double(utcSecond) / 86400.0

		// Calculate Julian Centuries
		let t = (jd - 2451545.0) / 36525.0

		// Calculate solar coordinates
		let sunLongitude = calculateMeanSunLongitude(t: t)
		let obliquity = calculateObliquity(t: t)

		// Calculate declination
		let declination = calculateDeclination(longitude: sunLongitude, obliquity: obliquity)

		// Calculate hour angle
		let greenwichMeanSiderealTime = calculateGMST(jd: jd)
		let localMeanSiderealTime = greenwichMeanSiderealTime + location.longitude / 15.0
		let hourAngle = localMeanSiderealTime * 15.0 - sunLongitude

		// Convert to radians
		let lat = location.latitude * .pi / 180.0
		let dec = declination * .pi / 180.0
		let ha = hourAngle * .pi / 180.0

		// Calculate altitude (elevation)
		let sinAlt = sin(lat) * sin(dec) + cos(lat) * cos(dec) * cos(ha)
		let altitude = asin(sinAlt) * 180.0 / .pi

		// Calculate azimuth
		let cosAz = (sin(dec) - sin(lat) * sinAlt) / (cos(lat) * cos(asin(sinAlt)))
		let sinAz = -sin(ha) * cos(dec) / cos(asin(sinAlt))
		var azimuth = atan2(sinAz, cosAz) * 180.0 / .pi
		azimuth = (azimuth + 360.0).truncatingRemainder(dividingBy: 360.0)

		return SolarPosition(elevation: altitude, azimuth: azimuth)
	}

	private static func julianDayNumber(year: Int, month: Int, day: Int) -> Double {
		let a = (14 - month) / 12
		let y = year + 4800 - a
		let m = month + 12 * a - 3

		let jdn = day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045
		return Double(jdn)
	}

	private static func calculateMeanSunLongitude(t: Double) -> Double {
		// Mean longitude of the sun (in degrees)
		let L0 = 280.46646 + (36000.76983 + 0.0003032 * t) * t
		return L0.truncatingRemainder(dividingBy: 360.0)
	}

	private static func calculateObliquity(t: Double) -> Double {
		// Mean obliquity of the ecliptic
		let e0 = 23.0 + 26.0 / 60.0 + 21.448 / 3600.0
		let e = e0 - (46.8150 + (0.00059 - 0.001813 * t) * t) * t / 3600.0
		return e
	}

	private static func calculateDeclination(longitude: Double, obliquity: Double) -> Double {
		let lambda = longitude * .pi / 180.0
		let eps = obliquity * .pi / 180.0

		let sinDec = sin(eps) * sin(lambda)
		let dec = asin(sinDec) * 180.0 / .pi

		return dec
	}

	private static func calculateGMST(jd: Double) -> Double {
		// Greenwich Mean Sidereal Time
		let jd0 = floor(jd + 0.5) - 0.5
		let h = (jd - jd0) * 24.0

		let gmst = 6.697374558 + (0.06570982441908 * (jd0 - 2451545.0)) + (1.00273790935 * h)
		return gmst.truncatingRemainder(dividingBy: 24.0)
	}
}
