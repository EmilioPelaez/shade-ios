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
}
