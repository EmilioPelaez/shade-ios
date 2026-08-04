import CoreLocation
import SwiftUI

extension CLHeading {
	/// The device's facing, clockwise from north. `trueHeading` is negative until a
	/// location fix supplies the declination, so the magnetic reading stands in
	/// until then. A negative accuracy means the compass is being interfered with
	/// and neither reading can be trusted.
	nonisolated var usableHeading: Angle? {
		guard headingAccuracy >= 0 else { return nil }
		return .degrees(trueHeading >= 0 ? trueHeading : magneticHeading)
	}
}
