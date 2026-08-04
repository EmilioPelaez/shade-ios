import SwiftUI
import Models
import CGMath

public struct ShadeSizeView: View, Animatable {
	static let showsLightProgress = false

	var shadeSize: ShadeSize
	/// Turns the whole scene: the post and the shadow it casts alike.
	var rotation: Angle
	/// Turns the post within the scene, leaving the shadow's bearing alone.
	var postRotation: Angle
	var sunElevation: Double
	var cloudCover: Double
	var postWidthFraction: Double

	nonisolated private static let clearSkyBlurFactor = 0.01
	nonisolated private static let cloudBlurSpread = 0.09
	nonisolated private static let cloudShadowFade = 0.65

	private static let fullBrightnessElevation = 3.0
	private static let fullDarknessElevation = -0.5
	private static let minimumBrightness = 0.25

	var lightProgress: Double {
		let span = Self.fullBrightnessElevation - Self.fullDarknessElevation

		return min(max((sunElevation - Self.fullDarknessElevation) / span, 0), 1)
	}

	var postBrightness: Double {
		Self.minimumBrightness + (1 - Self.minimumBrightness) * lightProgress
	}

	/// Below the horizon the hull degenerates to the post's own square, whose sharp
	/// corners would show through the post's rounded ones.
	var castsShadow: Bool {
		hypot(shadeSize.northing, shadeSize.easting) > 0.001
	}

	/// Scaled as a percentage rather than as the 0...1 opacity directly, because
	/// `ScaledMetric` rounds and a fractional base would collapse to a constant.
	@ScaledMetric private var typeScale = 100.0

	private static let baseShadowOpacity = 0.25

	var shadowOpacity: Double {
		let clampedTypeScale = max(100, typeScale)
		let scaled = min(Self.baseShadowOpacity * (clampedTypeScale / 100 * 3), 1)

		return scaled * lightProgress * Self.cloudShadowWeight(for: cloudCover)
	}

	nonisolated static func cloudShadowWeight(for cloudCover: Double) -> Double {
		1 - cloudShadowFade * min(max(cloudCover, 0), 1)
	}

	nonisolated static func cloudBlurFactor(for cloudCover: Double) -> Double {
		clearSkyBlurFactor + cloudBlurSpread * min(max(cloudCover, 0), 1)
	}

	public init(
		shadeSize: ShadeSize,
		rotation: Angle = .zero,
		postRotation: Angle = .zero,
		sunElevation: Double = 90,
		cloudCover: Double = 0,
		postWidthFraction: Double = 1.0 / 3.0
	) {
		self.shadeSize = shadeSize
		self.rotation = rotation
		self.postRotation = postRotation
		self.sunElevation = sunElevation
		self.cloudCover = cloudCover
		self.postWidthFraction = postWidthFraction
	}

	/// A `Canvas` redraws rather than interpolating, so everything that should
	/// animate has to be handed to SwiftUI explicitly.
	public nonisolated var animatableData: AnimatablePair<
		AnimatablePair<Double, Double>,
		AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, Double>>
	> {
		get {
			AnimatablePair(
				AnimatablePair(shadeSize.northing, shadeSize.easting),
				AnimatablePair(
					AnimatablePair(rotation.degrees, postRotation.degrees),
					AnimatablePair(sunElevation, cloudCover)
				)
			)
		}
		set {
			shadeSize = ShadeSize(northing: newValue.first.first, easting: newValue.first.second)
			rotation = .degrees(newValue.second.first.first)
			postRotation = .degrees(newValue.second.first.second)
			sunElevation = newValue.second.second.first
			cloudCover = newValue.second.second.second
		}
	}

	public var body: some View {
		Canvas { context, size in
			let metrics = Metrics(
				size: size,
				rotation: rotation,
				postRotation: postRotation,
				cloudCover: cloudCover,
				postWidthFraction: postWidthFraction
			)

			if castsShadow {
				context.drawLayer { layer in
					layer.addFilter(.blur(radius: metrics.shadowBlurRadius))
					layer.fill(
						shadowPath(for: metrics),
						with: .color(.gray.opacity(shadowOpacity))
					)
				}
			}
			context.fill(
				postPath(for: metrics),
				// Perceptual mixing crushes the dark end, rendering low brightness
				// values as effectively black.
				with: .color(.blue.mix(with: .black, by: 1 - postBrightness, in: .device))
			)

			if Self.showsLightProgress {
				context.draw(
					Text(lightProgress.formatted(.number.precision(.fractionLength(2))))
						.font(.caption.monospacedDigit())
						.foregroundStyle(.white),
					at: metrics.center
				)
			}
		}
	}

	/// The post, plus the same square translated by the shadow offset, wrapped in
	/// their convex hull.
	private func shadowPath(for metrics: Metrics) -> Path {
		let translation = CGPoint(
			x: shadeSize.easting * metrics.scale,
			y: -shadeSize.northing * metrics.scale
		).applying(CGAffineTransform(rotationAngle: metrics.rotation.radians))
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
			.applying(metrics.postTransform)
	}
}

private extension ShadeSizeView {
	struct Metrics {
		let center: CGPoint
		let squareSize: CGFloat
		let scale: CGFloat
		let rotation: Angle
		let postRotation: Angle
		let cloudCover: Double

		init(
			size: CGSize,
			rotation: Angle,
			postRotation: Angle = .zero,
			cloudCover: Double = 0,
			postWidthFraction: Double
		) {
			let minDimension = min(size.width, size.height)
			center = CGPoint(x: size.width / 2, y: size.height / 2)
			squareSize = minDimension * postWidthFraction
			// A metre of shadow is drawn at half the post's width, compressing the
			// shadow so low-sun shadows stay nearer the canvas.
			scale = squareSize / 2
			self.rotation = rotation
			self.postRotation = postRotation
			self.cloudCover = cloudCover
		}

		var postTransform: CGAffineTransform {
			CGAffineTransform(translationX: center.x, y: center.y)
				.rotated(by: (rotation + postRotation).radians)
				.translatedBy(x: -center.x, y: -center.y)
		}

		var shadowBlurRadius: CGFloat {
			squareSize * 0.02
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
			let transform = postTransform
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

#Preview("Scene rotated") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), rotation: .degrees(30))
}

#Preview("Post rotated") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), postRotation: .degrees(30))
}

#Preview("Both rotated") {
	ShadeSizeView(
		shadeSize: ShadeSize(northing: -1.5, easting: -0.8),
		rotation: .degrees(30),
		postRotation: .degrees(30)
	)
}

#Preview("Sun low") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), sunElevation: 1.5)
}

#Preview("Sun at horizon") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -8, easting: -4), sunElevation: 0)
}

#Preview("Half-width post") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), postWidthFraction: 0.5)
}

#Preview("Overcast") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), cloudCover: 1)
}

#Preview("Partly cloudy") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), cloudCover: 0.5)
}

#Preview("Sun below horizon") {
	ShadeSizeView(shadeSize: ShadeSize(northing: 0, easting: 0), sunElevation: -1)
}
