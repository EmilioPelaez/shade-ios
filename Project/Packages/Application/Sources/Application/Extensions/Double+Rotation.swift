import Foundation

extension Double {
	/// The post is a square, so every quarter turn is indistinguishable from
	/// upright. Snapping to the nearest one travels at most 45 degrees, where
	/// snapping to a whole turn could unwind up to 180.
	///
	/// The trade is that the reset doesn't always undo the drag: from 80 degrees
	/// the post continues forward to 90 rather than returning to 0. Both land on
	/// the same silhouette.
	var nearestQuarterTurn: Double {
		(self / 90).rounded() * 90
	}

	/// Folds the receiver, read as degrees, into (-180, 180].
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
