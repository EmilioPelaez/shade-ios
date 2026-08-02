import SwiftUI
import Models

public struct ShadeSizeView: View, Animatable {
	var shadeSize: ShadeSize
	/// How far the post is turned about its own axis. The shadow's direction is set
	/// by the sun, so this changes the silhouette without moving where it falls.
	var rotation: Angle

	/// The shadow deepens as text scales up: someone who has asked for larger type
	/// likely wants more contrast between the shadow and the sky behind it.
	///
	/// Scaled as a percentage rather than as the 0...1 opacity directly, because
	/// `ScaledMetric` rounds and a fractional base would collapse to a constant.
	@ScaledMetric private var typeScale = 100.0

	/// Opacity at the default text size, before scaling.
	private static let baseShadowOpacity = 0.3

	var shadowOpacity: Double {
		min(Self.baseShadowOpacity * (typeScale / 100 * 2.5), 1)
	}

	public init(shadeSize: ShadeSize, rotation: Angle = .zero) {
		self.shadeSize = shadeSize
		self.rotation = rotation
	}

	/// A `Canvas` redraws rather than interpolating, so everything that should
	/// animate — the shadow's extent and the post's own rotation — has to be handed
	/// to SwiftUI explicitly.
	public nonisolated var animatableData: AnimatablePair<AnimatablePair<Double, Double>, Double> {
		get {
			AnimatablePair(
				AnimatablePair(shadeSize.northing, shadeSize.easting),
				rotation.degrees
			)
		}
		set {
			shadeSize = ShadeSize(northing: newValue.first.first, easting: newValue.first.second)
			rotation = .degrees(newValue.second)
		}
	}

	public var body: some View {
		Canvas { context, size in
			let metrics = Metrics(size: size, rotation: rotation)

			context.fill(
				shadowPath(for: metrics),
				with: .color(.gray.opacity(shadowOpacity))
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
			.applying(metrics.rotationTransform)
	}
}

private extension ShadeSizeView {
	/// Canvas-relative geometry, derived once per draw.
	struct Metrics {
		let center: CGPoint
		let squareSize: CGFloat
		let scale: CGFloat
		let rotation: Angle

		init(size: CGSize, rotation: Angle) {
			let minDimension = min(size.width, size.height)
			center = CGPoint(x: size.width / 2, y: size.height / 2)
			squareSize = minDimension / 3
			scale = minDimension / 6
			self.rotation = rotation
		}

		/// Turns the post about its own centre, leaving the canvas axes — and so the
		/// compass directions the shadow is measured in — untouched.
		var rotationTransform: CGAffineTransform {
			CGAffineTransform(translationX: center.x, y: center.y)
				.rotated(by: rotation.radians)
				.translatedBy(x: -center.x, y: -center.y)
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
			let transform = rotationTransform
			return [
				CGPoint(x: rect.minX, y: rect.minY),
				CGPoint(x: rect.maxX, y: rect.minY),
				CGPoint(x: rect.maxX, y: rect.maxY),
				CGPoint(x: rect.minX, y: rect.maxY),
			].map { $0.applying(transform) }
		}
	}
}

#Preview("Aligned") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8))
}

#Preview("Rotated") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), rotation: .degrees(30))
}
