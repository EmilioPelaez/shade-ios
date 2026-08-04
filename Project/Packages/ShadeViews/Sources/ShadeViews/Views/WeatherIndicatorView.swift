import Pow
import SwiftUI
import UIToolKit

/// Takes the mark and legal URLs rather than a WeatherKit type so this package
/// stays presentational. Apple requires both the mark and a link to the legal
/// page wherever WeatherKit data is shown, so the view renders nothing at all
/// unless it has them — better to omit the indicator than to show the data
/// without its attribution.
///
/// Nothing is drawn behind the content: it sits straight on the sky, so `tint`
/// does all of the contrast work and the caller owns picking one that reads
/// against the sky currently on screen.
public struct WeatherIndicatorView: View {
	let cloudCover: Double
	let temperature: Measurement<UnitTemperature>?
	let markURL: URL?
	let legalPageURL: URL?
	let tint: Color

	@ScaledMetric private var symbolSize: CGFloat = 22
	@ScaledMetric private var markWidth: CGFloat = 60
	@ScaledMetric private var markHeight: CGFloat = 14
	@ScaledMetric private var spacing: CGFloat = .paddingSmall

	public init(
		cloudCover: Double,
		temperature: Measurement<UnitTemperature>?,
		markURL: URL?,
		legalPageURL: URL?,
		tint: Color
	) {
		self.cloudCover = cloudCover
		self.temperature = temperature
		self.markURL = markURL
		self.legalPageURL = legalPageURL
		self.tint = tint
	}

	/// Three bands is as much as the visualization itself distinguishes.
	var symbolName: String {
		switch cloudCover {
		case ..<0.25: "sun.max.fill"
		case ..<0.7: "cloud.sun.fill"
		default: "cloud.fill"
		}
	}

	/// Whole degrees: the visualization is approximate, and a decimal would imply
	/// a precision nothing else on the screen claims.
	var temperatureText: String? {
		guard let temperature else { return nil }

		return temperature.formatted(
			.measurement(
				width: .narrow,
				usage: .weather,
				numberFormatStyle: .number.precision(.fractionLength(0))
			)
		)
	}

	var accessibilityDescription: String {
		let percentage = Int((cloudCover * 100).rounded())
		let cover = "\(percentage) percent cloud cover."
		let source = "Weather data from Apple Weather."

		guard let temperatureText else { return "\(cover) \(source)" }

		return "\(temperatureText). \(cover) \(source)"
	}

	/// Both URLs or nothing, so the two can't disagree about whether there is an
	/// indicator to show.
	var isVisible: Bool {
		markURL != nil && legalPageURL != nil
	}

	public var body: some View {
		// A container the conditional content can transition inside of. Empty it
		// has no size, so this lays out exactly as returning nothing did.
		ZStack {
			if let markURL, let legalPageURL {
				content(markURL: markURL, legalPageURL: legalPageURL)
					// Symmetric: one angle covers both halves, since the transition
					// animates in from it and back out towards it. The indicator
					// leaves by the door it came in.
					.transition(
						.movingParts.move(angle: .degrees(0))
							.combined(with: .opacity)
					)
			}
		}
		// Nothing in this transition carries its own timing, so unlike the poof
		// version, this is the only thing driving it.
		.animation(.easeInOut(duration: 0.3), value: isVisible)
	}

	private func content(markURL: URL, legalPageURL: URL) -> some View {
		// Leading rather than centered: the indicator is anchored to a corner, so
		// the two rows sharing a left edge is what makes them read as one block.
		VStack(alignment: .leading, spacing: spacing) {
			// Baseline rather than centered, so the symbol sits on the same line the
			// temperature does instead of floating against its cap height.
			HStack(alignment: .firstTextBaseline, spacing: spacing) {
				Image(systemName: symbolName)
					.font(.system(size: symbolSize))
					.symbolRenderingMode(.hierarchical)

				if let temperatureText {
					Text(temperatureText)
						.font(.headline)
				}
			}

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
		.foregroundStyle(tint)
		.accessibilityElement(children: .combine)
		.accessibilityLabel(accessibilityDescription)
	}
}

#Preview("Clear, bright sky") {
	WeatherIndicatorView(
		cloudCover: 0,
		temperature: Measurement(value: 24, unit: .celsius),
		markURL: URL(string: "https://example.com/mark.png"),
		legalPageURL: URL(string: "https://example.com/legal"),
		tint: .black
	)
	.frame(maxWidth: .infinity, maxHeight: .infinity)
	.background(Color(red: 1, green: 0.92, blue: 0.68))
}

#Preview("Overcast, dark sky") {
	WeatherIndicatorView(
		cloudCover: 1,
		temperature: Measurement(value: 3, unit: .celsius),
		markURL: URL(string: "https://example.com/mark.png"),
		legalPageURL: URL(string: "https://example.com/legal"),
		tint: .white
	)
	.frame(maxWidth: .infinity, maxHeight: .infinity)
	.background(Color(red: 0.05, green: 0.05, blue: 0.12))
}

#Preview("No attribution — renders nothing") {
	WeatherIndicatorView(
		cloudCover: 1,
		temperature: Measurement(value: 3, unit: .celsius),
		markURL: nil,
		legalPageURL: nil,
		tint: .white
	)
}
