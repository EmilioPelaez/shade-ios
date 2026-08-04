import CoreGraphics

extension [CGPoint] {
	var convexHull: [CGPoint] {
		guard count > 2 else { return self }

		let sorted = self.sorted { a, b in
			a.x == b.x ? a.y < b.y : a.x < b.x
		}

		var lower: [CGPoint] = []
		for point in sorted {
			while lower.count >= 2, cross(lower[lower.count - 2], lower[lower.count - 1], point) <= 0 {
				lower.removeLast()
			}
			lower.append(point)
		}

		var upper: [CGPoint] = []
		for point in sorted.reversed() {
			while upper.count >= 2, cross(upper[upper.count - 2], upper[upper.count - 1], point) <= 0 {
				upper.removeLast()
			}
			upper.append(point)
		}

		lower.removeLast()
		upper.removeLast()

		return lower + upper
	}

	private func cross(_ o: CGPoint, _ a: CGPoint, _ b: CGPoint) -> Double {
		(a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
	}
}
