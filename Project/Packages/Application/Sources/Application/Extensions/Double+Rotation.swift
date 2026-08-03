import Foundation

extension Double {
	/// The nearest multiple of 360, reading the receiver as degrees.
	///
	/// Resetting to this rather than to zero turns the post the short way back to
	/// upright: a rotation of 730 degrees settles at 720, not by unwinding two
	/// whole turns. Folding the angle at the end of a drag instead would look
	/// wrong — a square at 80 degrees is identical to one at -10, so the reset
	/// would then rotate forwards rather than undoing the drag.
	var nearestFullTurn: Double {
		(self / 360).rounded() * 360
	}

	/// The receiver, read as degrees, folded into (-180, 180].
	///
	/// Applied to the restored rotation at launch: a persisted angle of several
	/// turns would otherwise be assigned into an animated transaction and spin the
	/// post all the way round before settling.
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
