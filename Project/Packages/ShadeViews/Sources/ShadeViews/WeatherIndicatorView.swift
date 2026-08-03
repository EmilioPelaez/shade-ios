import SwiftUI
import UIToolKit

/// Shows how cloudy it is, alongside the Apple Weather mark.
///
/// Takes the mark and legal URLs rather than a WeatherKit type so this package
/// stays presentational. Apple requires both the mark and a link to the legal
/// page wherever WeatherKit data is shown, so the view renders nothing at all
/// unless it has them — better to omit the indicator than to show the data
/// without its attribution.
public struct WeatherIndicatorView: View {
	let cloudCover: Double
	let markURL: URL?
	let legalPageURL: URL?

	@ScaledMetric private var symbolSize: CGFloat = 22
	@ScaledMetric private var markWidth: CGFloat = 60
	@ScaledMetric private var markHeight: CGFloat = 14
	@ScaledMetric private var spacing: CGFloat = 6

	public init(cloudCover: Double, markURL: URL?, legalPageURL: URL?) {
		self.cloudCover = cloudCover
		self.markURL = markURL
		self.legalPageURL = legalPageURL
	}

	/// Three bands is as much as the visualization itself distinguishes.
	var symbolName: String {
		switch cloudCover {
		case ..<0.25: "sun.max.fill"
		case ..<0.7: "cloud.sun.fill"
		default: "cloud.fill"
		}
	}

	var accessibilityDescription: String {
		let percentage = Int((cloudCover * 100).rounded())

		return "\(percentage) percent cloud cover. Weather data from Apple Weather."
	}

	public var body: some View {
		if let markURL, let legalPageURL {
			content(markURL: markURL, legalPageURL: legalPageURL)
		}
	}

	private func content(markURL: URL, legalPageURL: URL) -> some View {
		VStack(spacing: spacing) {
			Image(systemName: symbolName)
				.font(.system(size: symbolSize))
				.symbolRenderingMode(.hierarchical)

			// The mark is served, never bundled — Apple can change it.
			Link(destination: legalPageURL) {
				AsyncImage(url: markURL) { image in
					image.resizable().scaledToFit()
				} placeholder: {
					// Same footprint as the loaded mark, so nothing shifts.
					Color.clear
				}
				.frame(width: markWidth, height: markHeight)
			}
		}
		.paddingMedium()
		// The sky behind this runs from near-black to pale yellow, so the glass
		// capsule is doing the contrast work rather than any fixed tint.
		.glassEffect(in: .rect(cornerRadius: markWidth / 3))
		.accessibilityElement(children: .combine)
		.accessibilityLabel(accessibilityDescription)
	}
}

#Preview("Clear") {
	WeatherIndicatorView(
		cloudCover: 0,
		markURL: URL(string: "https://example.com/mark.png"),
		legalPageURL: URL(string: "https://example.com/legal")
	)
}

#Preview("Overcast") {
	WeatherIndicatorView(
		cloudCover: 1,
		markURL: URL(string: "https://example.com/mark.png"),
		legalPageURL: URL(string: "https://example.com/legal")
	)
}

#Preview("No attribution — renders nothing") {
	WeatherIndicatorView(cloudCover: 1, markURL: nil, legalPageURL: nil)
}
