import SwiftUI
import Models

public struct ShadeSizeView: View, @MainActor Animatable {
	var shadeSize: ShadeSize

	public init(shadeSize: ShadeSize) {
		self.shadeSize = shadeSize
	}

	/// A `Canvas` redraws rather than interpolating, so the shadow's extent has to
	/// be handed to SwiftUI explicitly for it to animate between two sun positions.
	public var animatableData: AnimatablePair<Double, Double> {
		get { AnimatablePair(shadeSize.northing, shadeSize.easting) }
		set { shadeSize = ShadeSize(northing: newValue.first, easting: newValue.second) }
	}

	public var body: some View {
		Canvas { context, size in
			let metrics = Metrics(size: size)

			context.fill(
				shadowPath(for: metrics),
				with: .color(.gray.opacity(0.3))
			)
			context.fill(
				postPath(for: metrics),
				with: .color(.blue)
			)
		}
	}

	/// The post, plus the same square translated by the shadow offset, wrapped in
	/// their convex hull — the silhouette an extruded post casts on the ground.
	private func shadowPath(for metrics: Metrics) -> Path {
		let translation = CGPoint(
			x: shadeSize.easting * metrics.scale,
			y: -shadeSize.northing * metrics.scale
		)
		let postCorners = metrics.postCorners
		let shadowCorners = postCorners.map {
			CGPoint(x: $0.x + translation.x, y: $0.y + translation.y)
		}

		let hull = (postCorners + shadowCorners).convexHull
		guard let first = hull.first else { return Path() }

		var path = Path()
		path.move(to: first)
		for point in hull.dropFirst() {
			path.addLine(to: point)
		}
		path.closeSubpath()

		return path
	}

	private func postPath(for metrics: Metrics) -> Path {
		Path(roundedRect: metrics.postRect, cornerRadius: 2)
	}
}

private extension ShadeSizeView {
	/// Canvas-relative geometry, derived once per draw.
	struct Metrics {
		let center: CGPoint
		let squareSize: CGFloat
		let scale: CGFloat

		init(size: CGSize) {
			let minDimension = min(size.width, size.height)
			center = CGPoint(x: size.width / 2, y: size.height / 2)
			squareSize = minDimension / 3
			scale = minDimension / 6
		}

		var postRect: CGRect {
			CGRect(
				x: center.x - squareSize / 2,
				y: center.y - squareSize / 2,
				width: squareSize,
				height: squareSize
			)
		}

		var postCorners: [CGPoint] {
			let rect = postRect
			return [
				CGPoint(x: rect.minX, y: rect.minY),
				CGPoint(x: rect.maxX, y: rect.minY),
				CGPoint(x: rect.maxX, y: rect.maxY),
				CGPoint(x: rect.minX, y: rect.maxY),
			]
		}
	}
}

#Preview {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8))
}
