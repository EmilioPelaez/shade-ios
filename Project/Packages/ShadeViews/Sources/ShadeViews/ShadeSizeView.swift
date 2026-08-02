import SwiftUI
import Models

public struct ShadeSizeView: View {
	let shadeSize: ShadeSize

	public init(shadeSize: ShadeSize) {
		self.shadeSize = shadeSize
	}

	public var body: some View {
		Canvas { context, size in
			let center = CGPoint(x: size.width / 2, y: size.height / 2)
			let minDimension = min(size.width, size.height)
			let squareSize = minDimension / 3
			let scale: CGFloat = minDimension / 6

			// Shadow translation
			let shadowTranslation = CGPoint(
				x: shadeSize.easting * scale,
				y: -shadeSize.northing * scale
			)

			// Post corners
			let halfSize = squareSize / 2
			let postCorners = [
				CGPoint(x: center.x - halfSize, y: center.y - halfSize), // top-left
				CGPoint(x: center.x + halfSize, y: center.y - halfSize), // top-right
				CGPoint(x: center.x + halfSize, y: center.y + halfSize), // bottom-right
				CGPoint(x: center.x - halfSize, y: center.y + halfSize)  // bottom-left
			]

			// Shadow corners (translated)
			let shadowCorners = postCorners.map { point in
				CGPoint(x: point.x + shadowTranslation.x, y: point.y + shadowTranslation.y)
			}

			// Combine all points and compute convex hull
			let allPoints = postCorners + shadowCorners
			let hullPoints = convexHull(allPoints)

			// Main shadow path - draw convex hull
			var shadowPath = Path()
			if !hullPoints.isEmpty {
				shadowPath.move(to: hullPoints[0])
				for point in hullPoints.dropFirst() {
					shadowPath.addLine(to: point)
				}
				shadowPath.closeSubpath()

				context.fill(
					shadowPath,
					with: .color(.gray.opacity(0.3))
				)
			}

			// Post (solid blue square in center)
			let postRect = CGRect(
				x: center.x - squareSize / 2,
				y: center.y - squareSize / 2,
				width: squareSize,
				height: squareSize
			)
			context.fill(
				Path(roundedRect: postRect, cornerRadius: 2),
				with: .color(.blue)
			)
		}
	}

	private func convexHull(_ points: [CGPoint]) -> [CGPoint] {
		guard points.count > 2 else { return points }

		let sorted = points.sorted { a, b in
			a.x == b.x ? a.y < b.y : a.x < b.x
		}

		var lower: [CGPoint] = []
		for point in sorted {
			while lower.count >= 2 && cross(lower[lower.count - 2], lower[lower.count - 1], point) <= 0 {
				lower.removeLast()
			}
			lower.append(point)
		}

		var upper: [CGPoint] = []
		for point in sorted.reversed() {
			while upper.count >= 2 && cross(upper[upper.count - 2], upper[upper.count - 1], point) <= 0 {
				upper.removeLast()
			}
			upper.append(point)
		}

		lower.removeLast()
		upper.removeLast()

		return lower + upper
	}

	private func cross(_ o: CGPoint, _ a: CGPoint, _ b: CGPoint) -> Double {
		return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
	}
}

#Preview {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8))
}
