import Foundation
import CoreLocation
import Models

public struct ShadeCalculator {
	public static func calculateSolarPosition(
		location: CLLocationCoordinate2D,
		date: Date
	) -> SolarPosition {
		let jd = julianDay(from: date)
		let t = (jd - 2451545.0) / 36525.0

		// Apparent solar coordinates
		let longitude = calculateApparentSunLongitude(t: t)
		let obliquity = calculateObliquity(t: t)
		let declination = calculateDeclination(longitude: longitude, obliquity: obliquity)
		let rightAscension = calculateRightAscension(longitude: longitude, obliquity: obliquity)

		// Hour angle: how far the sun is from the local meridian
		let greenwichMeanSiderealTime = calculateGMST(jd: jd)
		let localMeanSiderealTime = greenwichMeanSiderealTime + location.longitude / 15.0
		let hourAngle = localMeanSiderealTime * 15.0 - rightAscension

		// Convert to radians
		let lat = location.latitude * .pi / 180.0
		let dec = declination * .pi / 180.0
		let ha = hourAngle * .pi / 180.0

		// Calculate altitude (elevation)
		let sinAlt = sin(lat) * sin(dec) + cos(lat) * cos(dec) * cos(ha)
		let alt = asin(sinAlt)
		let altitude = alt * 180.0 / .pi

		// Calculate azimuth, measured clockwise from north
		let cosAz = (sin(dec) - sin(lat) * sinAlt) / (cos(lat) * cos(alt))
		let sinAz = -sin(ha) * cos(dec) / cos(alt)
		var azimuth = atan2(sinAz, cosAz) * 180.0 / .pi
		azimuth = (azimuth + 360.0).truncatingRemainder(dividingBy: 360.0)

		return SolarPosition(elevation: altitude, azimuth: azimuth)
	}

	private static func julianDay(from date: Date) -> Double {
		// A Date is an absolute instant, so the Julian Day follows from the Unix
		// epoch directly. No calendar or time zone conversion is involved.
		date.timeIntervalSince1970 / 86400.0 + 2440587.5
	}

	private static func calculateMeanSunLongitude(t: Double) -> Double {
		// Geometric mean longitude of the sun (in degrees)
		let L0 = 280.46646 + (36000.76983 + 0.0003032 * t) * t
		return L0.truncatingRemainder(dividingBy: 360.0)
	}

	private static func calculateMeanAnomaly(t: Double) -> Double {
		// Geometric mean anomaly of the sun (in degrees)
		357.52911 + (35999.05029 - 0.0001537 * t) * t
	}

	private static func calculateEquationOfCenter(t: Double) -> Double {
		// Correction for the eccentricity of Earth's orbit, up to ±1.9 degrees
		let m = calculateMeanAnomaly(t: t) * .pi / 180.0
		return sin(m) * (1.914602 - (0.004817 + 0.000014 * t) * t)
			+ sin(2 * m) * (0.019993 - 0.000101 * t)
			+ sin(3 * m) * 0.000289
	}

	private static func calculateApparentSunLongitude(t: Double) -> Double {
		// True longitude, corrected for nutation and aberration
		let trueLongitude = calculateMeanSunLongitude(t: t) + calculateEquationOfCenter(t: t)
		let omega = (125.04 - 1934.136 * t) * .pi / 180.0
		return trueLongitude - 0.00569 - 0.00478 * sin(omega)
	}

	private static func calculateObliquity(t: Double) -> Double {
		// Mean obliquity of the ecliptic, corrected for nutation
		let e0 = 23.0 + 26.0 / 60.0 + 21.448 / 3600.0
		let e = e0 - (46.8150 + (0.00059 - 0.001813 * t) * t) * t / 3600.0
		let omega = (125.04 - 1934.136 * t) * .pi / 180.0
		return e + 0.00256 * cos(omega)
	}

	private static func calculateDeclination(longitude: Double, obliquity: Double) -> Double {
		let lambda = longitude * .pi / 180.0
		let eps = obliquity * .pi / 180.0

		let sinDec = sin(eps) * sin(lambda)
		let dec = asin(sinDec) * 180.0 / .pi

		return dec
	}

	private static func calculateRightAscension(longitude: Double, obliquity: Double) -> Double {
		// The sun's ecliptic longitude projected onto the celestial equator. This
		// is what the hour angle is measured against, not the longitude itself.
		let lambda = longitude * .pi / 180.0
		let eps = obliquity * .pi / 180.0

		let ra = atan2(cos(eps) * sin(lambda), cos(lambda)) * 180.0 / .pi
		return (ra + 360.0).truncatingRemainder(dividingBy: 360.0)
	}

	private static func calculateGMST(jd: Double) -> Double {
		// Greenwich Mean Sidereal Time
		let jd0 = floor(jd + 0.5) - 0.5
		let h = (jd - jd0) * 24.0

		let gmst = 6.697374558 + (0.06570982441908 * (jd0 - 2451545.0)) + (1.00273790935 * h)
		return gmst.truncatingRemainder(dividingBy: 24.0)
	}
}
