import Foundation

extension Double {
	var nearestQuarterTurn: Double {
		(self / 90).rounded() * 90
	}

	/// Folds the receiver, read as degrees, into (-180, 180].
	var wrappedToHalfTurn: Double {
		let fullTurn = 360.0
		var wrapped = truncatingRemainder(dividingBy: fullTurn)

		if wrapped > fullTurn / 2 {
			wrapped -= fullTurn
		} else if wrapped <= -fullTurn / 2 {
			wrapped += fullTurn
		}

		return wrapped
	}
}
