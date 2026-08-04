import Pow
import SwiftUI
import UIToolKit

public struct WeatherIndicatorView: View {
	let cloudCover: Double
	let temperature: Measurement<UnitTemperature>?
	let lightMarkURL: URL?
	let darkMarkURL: URL?
	let legalPageURL: URL?

	/// Set by whoever draws the background behind the indicator, so the mark and
	/// the text stay legible over it.
	@Environment(\.colorScheme) private var colorScheme

	@ScaledMetric private var symbolSize: CGFloat = 22
	@ScaledMetric private var markWidth: CGFloat = 60
	@ScaledMetric private var markHeight: CGFloat = 14
	@ScaledMetric private var spacing: CGFloat = .paddingSmall

	public init(
		cloudCover: Double,
		temperature: Measurement<UnitTemperature>?,
		lightMarkURL: URL?,
		darkMarkURL: URL?,
		legalPageURL: URL?
	) {
		self.cloudCover = cloudCover
		self.temperature = temperature
		self.lightMarkURL = lightMarkURL
		self.darkMarkURL = darkMarkURL
		self.legalPageURL = legalPageURL
	}

	var markURL: URL? {
		colorScheme == .dark ? darkMarkURL : lightMarkURL
	}

	var symbolName: String {
		switch cloudCover {
		case ..<0.25: "sun.max.fill"
		case ..<0.7: "cloud.sun.fill"
		default: "cloud.fill"
		}
	}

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

	var isVisible: Bool {
		markURL != nil && legalPageURL != nil
	}

	public var body: some View {
		ZStack {
			if let markURL, let legalPageURL {
				content(markURL: markURL, legalPageURL: legalPageURL)
					.transition(
						.movingParts.move(angle: .degrees(0))
							.combined(with: .opacity)
					)
			}
		}
		.animation(.easeInOut(duration: 0.3), value: isVisible)
	}

	private func content(markURL: URL, legalPageURL: URL) -> some View {
		VStack(alignment: .leading, spacing: spacing) {
			HStack(alignment: .firstTextBaseline, spacing: spacing) {
				Image(systemName: symbolName)
					.font(.system(size: symbolSize))
					.symbolRenderingMode(.hierarchical)

				if let temperatureText {
					Text(temperatureText)
						.font(.headline)
				}
			}

			Link(destination: legalPageURL) {
				AsyncImage(url: markURL) { image in
					image.resizable().scaledToFit()
				} placeholder: {
					Color.clear
				}
				.frame(width: markWidth, height: markHeight)
			}
		}
		.foregroundStyle(.primary)
		.accessibilityElement(children: .combine)
		.accessibilityLabel(accessibilityDescription)
	}
}

#Preview("Clear, bright sky") {
	WeatherIndicatorView(
		cloudCover: 0,
		temperature: Measurement(value: 24, unit: .celsius),
		lightMarkURL: URL(string: "https://example.com/light-mark.png"),
		darkMarkURL: URL(string: "https://example.com/dark-mark.png"),
		legalPageURL: URL(string: "https://example.com/legal")
	)
	.frame(maxWidth: .infinity, maxHeight: .infinity)
	.background(Color(red: 1, green: 0.92, blue: 0.68))
	.environment(\.colorScheme, .light)
}

#Preview("Overcast, dark sky") {
	WeatherIndicatorView(
		cloudCover: 1,
		temperature: Measurement(value: 3, unit: .celsius),
		lightMarkURL: URL(string: "https://example.com/light-mark.png"),
		darkMarkURL: URL(string: "https://example.com/dark-mark.png"),
		legalPageURL: URL(string: "https://example.com/legal")
	)
	.frame(maxWidth: .infinity, maxHeight: .infinity)
	.background(Color(red: 0.05, green: 0.05, blue: 0.12))
	.environment(\.colorScheme, .dark)
}

#Preview("No attribution — renders nothing") {
	WeatherIndicatorView(
		cloudCover: 1,
		temperature: Measurement(value: 3, unit: .celsius),
		lightMarkURL: nil,
		darkMarkURL: nil,
		legalPageURL: nil
	)
}
