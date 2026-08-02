import Foundation

extension Double {
	/// The receiver, read as degrees, folded into (-180, 180]. Keeps an accumulated
	/// rotation from growing without bound so animating back to zero takes the
	/// short way round rather than unwinding every turn.
	var wrappedToHalfTurn: Double {
		var wrapped = truncatingRemainder(dividingBy: 360)

		if wrapped > 180 {
			wrapped -= 360
		} else if wrapped <= -180 {
			wrapped += 360
		}

		return wrapped
	}
}
