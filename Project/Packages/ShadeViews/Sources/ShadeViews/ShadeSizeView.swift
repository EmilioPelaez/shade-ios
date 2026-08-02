import SwiftUI
import Models

public struct ShadeSizeView: View {
	let shadeSize: ShadeSize
	let postSize: CGFloat = 20
	let scale: CGFloat = 20

	public init(shadeSize: ShadeSize) {
		self.shadeSize = shadeSize
	}

	public var body: some View {
		ZStack(alignment: .center) {
			// Background
			Color(.white)

			VStack(spacing: 0) {
				// Top padding / North indicator
				VStack(alignment: .center) {
					Text("N")
						.font(.caption)
						.foregroundStyle(.secondary)
					Spacer()
				}
				.frame(height: 40)

				// Main view with post and shadow
				HStack(spacing: 0) {
					// West indicator
					VStack(alignment: .trailing, spacing: 0) {
						Text("W")
							.font(.caption)
							.foregroundStyle(.secondary)
					}
					.frame(width: 40)

					// Canvas for shadow and post
					Canvas { context, size in
						let center = CGPoint(
							x: size.width / 2,
							y: size.height / 2
						)

						// Draw shadow line
						var shadowPath = Path()
						shadowPath.move(to: center)
						let shadowEnd = CGPoint(
							x: center.x + shadeSize.easting * scale,
							y: center.y - shadeSize.northing * scale
						)
						shadowPath.addLine(to: shadowEnd)

						context.stroke(
							shadowPath,
							with: .color(.gray.opacity(0.5)),
							lineWidth: 2
						)

						// Draw post (blue square)
						let postRect = CGRect(
							x: center.x - postSize / 2,
							y: center.y - postSize / 2,
							width: postSize,
							height: postSize
						)
						context.fill(
							Path(roundedRect: postRect, cornerRadius: 2),
							with: .color(.blue)
						)

						// Draw shadow end point
						let shadowEndRect = CGRect(
							x: shadowEnd.x - 4,
							y: shadowEnd.y - 4,
							width: 8,
							height: 8
						)
						context.fill(
							Path(ellipseIn: shadowEndRect),
							with: .color(.gray)
						)
					}
					.frame(maxWidth: .infinity, maxHeight: .infinity)
					.border(.separator)

					// East indicator
					VStack(alignment: .leading, spacing: 0) {
						Text("E")
							.font(.caption)
							.foregroundStyle(.secondary)
					}
					.frame(width: 40)
				}
				.frame(maxHeight: .infinity)

				// South indicator
				VStack(alignment: .center) {
					Spacer()
					Text("S")
						.font(.caption)
						.foregroundStyle(.secondary)
				}
				.frame(height: 40)
			}

			// Info overlay
			VStack(alignment: .leading, spacing: 8) {
				Text("Shadow Size")
					.font(.headline)
				HStack {
					VStack(alignment: .leading, spacing: 4) {
						Text("Northing")
							.font(.caption)
							.foregroundStyle(.secondary)
						Text(String(format: "%.2f m", shadeSize.northing))
							.font(.body)
					}
					Spacer()
					VStack(alignment: .leading, spacing: 4) {
						Text("Easting")
							.font(.caption)
							.foregroundStyle(.secondary)
						Text(String(format: "%.2f m", shadeSize.easting))
							.font(.body)
					}
				}
				.padding(8)
				.background(Color.white.opacity(0.95))
				.cornerRadius(6)
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
			.padding()
		}
	}
}

#Preview {
	ShadeSizeView(shadeSize: ShadeSize(northing: -1.0, easting: -0.5))
		.frame(height: 400)
}
