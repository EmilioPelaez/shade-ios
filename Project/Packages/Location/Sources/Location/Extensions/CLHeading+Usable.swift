import CoreLocation
import SwiftUI

extension CLHeading {
	nonisolated var usableHeading: Angle? {
		guard headingAccuracy >= 0 else { return nil }
		return .degrees(trueHeading >= 0 ? trueHeading : magneticHeading)
	}
}
