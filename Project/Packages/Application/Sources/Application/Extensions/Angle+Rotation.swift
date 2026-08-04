import SwiftUI

extension Angle {
	static let fullTurn = Angle.degrees(360)
	static let halfTurn = Angle.degrees(180)
	static let quarterTurn = Angle.degrees(90)

	var nearestQuarterTurn: Angle {
		.degrees((degrees / Self.quarterTurn.degrees).rounded() * Self.quarterTurn.degrees)
	}

	/// Folds the receiver into (-180°, 180°].
	var wrappedToHalfTurn: Angle {
		var wrapped = Angle.degrees(degrees.truncatingRemainder(dividingBy: Self.fullTurn.degrees))

		if wrapped > Self.halfTurn {
			wrapped -= Self.fullTurn
		} else if wrapped <= -Self.halfTurn {
			wrapped += Self.fullTurn
		}

		return wrapped
	}

	/// Rewrites the receiver, read as a wrapped compass reading, as the angle
	/// reached by turning the shortest way from `previous`. Without this a compass
	/// crossing north jumps by nearly a full turn, and the scene spins the long way
	/// round to catch up.
	func continuing(from previous: Angle) -> Angle {
		previous + (self - previous).wrappedToHalfTurn
	}
}
