import SwiftUI
import Models
import CGMath

public struct ShadeSizeView: View, Animatable {
	/// Debug only: draws `lightProgress` over the post. Flip to true to inspect it.
	static let showsLightProgress = false

	var shadeSize: ShadeSize
	/// How far the post is turned about its own axis. The shadow's direction is set
	/// by the sun, so this changes the silhouette without moving where it falls.
	var rotation: Angle
	/// The sun's elevation in degrees, which drives how dark the post is drawn.
	var sunElevation: Double

	/// The post is at full brightness while the sun is at or above this, so the
	/// dimming is already underway before the shadow disappears at the horizon.
	private static let fullBrightnessElevation = 3.0
	/// Fully dark at or below this. Near the horizon the sun drops roughly a
	/// quarter degree per minute, so half a degree is a couple of minutes past
	/// the point where the shadow stops being cast.
	private static let fullDarknessElevation = -0.5
	/// The bottom of the range rather than a clamp on it: at night the sky is
	/// nearly black too, and a post drawn at zero brightness would disappear into
	/// it entirely. Interpolating into this floor keeps the fade smooth all the way
	/// down, where clamping afterwards would flatten out before the sun had set.
	private static let minimumBrightness = 0.25

	/// How much light is left, 1 in full sun falling to 0 once the sun is below
	/// `fullDarknessElevation`. Drives both the post's brightness and the shadow's
	/// weight, so the two fade together.
	var lightProgress: Double {
		let span = Self.fullBrightnessElevation - Self.fullDarknessElevation

		return min(max((sunElevation - Self.fullDarknessElevation) / span, 0), 1)
	}

	var postBrightness: Double {
		Self.minimumBrightness + (1 - Self.minimumBrightness) * lightProgress
	}

	/// Below the horizon `ShadeSize` collapses to zero and the hull degenerates to
	/// the post's own square, whose sharp corners would show through the post's
	/// rounded ones. The threshold is in metres, well under a pixel once scaled,
	/// so a shadow shrinking towards nothing still fades out smoothly.
	var castsShadow: Bool {
		hypot(shadeSize.northing, shadeSize.easting) > 0.001
	}

	/// The shadow deepens as text scales up: someone who has asked for larger type
	/// likely wants more contrast between the shadow and the sky behind it.
	///
	/// Scaled as a percentage rather than as the 0...1 opacity directly, because
	/// `ScaledMetric` rounds and a fractional base would collapse to a constant.
	@ScaledMetric private var typeScale = 100.0

	/// Opacity at the default text size, before scaling.
	private static let baseShadowOpacity = 0.25

	var shadowOpacity: Double {
		let clampedTypeScale = max(100, typeScale)
		let scaled = min(Self.baseShadowOpacity * (clampedTypeScale / 100 * 3), 1)

		// Faded by the same progress as the post, so the shadow thins out as the
		// sun drops rather than staying solid until it vanishes at the horizon.
		return scaled * lightProgress
	}

	public init(shadeSize: ShadeSize, rotation: Angle = .zero, sunElevation: Double = 90) {
		self.shadeSize = shadeSize
		self.rotation = rotation
		self.sunElevation = sunElevation
	}

	/// A `Canvas` redraws rather than interpolating, so everything that should
	/// animate — the shadow's extent and the post's own rotation — has to be handed
	/// to SwiftUI explicitly.
	public nonisolated var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, Double>> {
		get {
			AnimatablePair(
				AnimatablePair(shadeSize.northing, shadeSize.easting),
				AnimatablePair(rotation.degrees, sunElevation)
			)
		}
		set {
			shadeSize = ShadeSize(northing: newValue.first.first, easting: newValue.first.second)
			rotation = .degrees(newValue.second.first)
			sunElevation = newValue.second.second
		}
	}

	public var body: some View {
		Canvas { context, size in
			let metrics = Metrics(size: size, rotation: rotation)

			if castsShadow {
				// Its own layer, so the blur applies to the shadow alone and leaves
				// the post drawn on top of it crisp.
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
				// Mixed in device space rather than perceptual: perceptual mixing
				// crushes the dark end, so a brightness of 0.1 came out effectively
				// black and the floor below did nothing.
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

		/// Softens the shadow's edge. Proportional to the post rather than fixed, so
		/// it reads the same at any canvas size.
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

#Preview("Sun low") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.5, easting: -0.8), sunElevation: 1.5)
}

#Preview("Sun at horizon") {
	ShadeSizeView(shadeSize: ShadeSize(northing: -8, easting: -4), sunElevation: 0)
}

#Preview("Sun below horizon") {
	ShadeSizeView(shadeSize: ShadeSize(northing: 0, easting: 0), sunElevation: -1)
}
