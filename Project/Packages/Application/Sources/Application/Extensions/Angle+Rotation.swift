import SwiftUI

extension Angle {
	static let fullTurn = Angle.degrees(360)
	static let halfTurn = Angle.degrees(180)
	static let quarterTurn = Angle.degrees(90)

	var nearestQuarterTurn: Angle {
		.degrees((degrees / Self.quarterTurn.degrees).rounded() * Self.quarterTurn.degrees)
	}

	var wrappedToHalfTurn: Angle {
		var wrapped = Angle.degrees(degrees.truncatingRemainder(dividingBy: Self.fullTurn.degrees))

		if wrapped > Self.halfTurn {
			wrapped -= Self.fullTurn
		} else if wrapped <= -Self.halfTurn {
			wrapped += Self.fullTurn
		}

		return wrapped
	}

	func continuing(from previous: Angle) -> Angle {
		previous + (self - previous).wrappedToHalfTurn
	}
}
