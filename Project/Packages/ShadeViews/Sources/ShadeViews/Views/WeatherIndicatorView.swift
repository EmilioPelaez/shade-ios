import Models
import Pow
import SwiftUI
import UIToolKit

public struct WeatherIndicatorView: View {
	/// Nil whenever the weather doesn't describe what's being shown — a picked
	/// location, or a time other than now.
	let conditions: WeatherConditions?

	/// Set by whoever draws the background behind the indicator, so the mark and
	/// the text stay legible over it.
	@Environment(\.colorScheme) private var colorScheme

	@ScaledMetric private var symbolSize: CGFloat = 22
	@ScaledMetric private var markWidth: CGFloat = 60
	@ScaledMetric private var markHeight: CGFloat = 14
	@ScaledMetric private var spacing: CGFloat = .paddingSmall

	public init(conditions: WeatherConditions?) {
		self.conditions = conditions
	}

	var cloudCover: Double {
		conditions?.cloudCover ?? 0
	}

	var temperature: Measurement<UnitTemperature>? {
		conditions?.temperature
	}

	var attribution: WeatherAttributionInfo? {
		conditions?.attribution
	}

	var markURL: URL? {
		guard let attribution else { return nil }
		return colorScheme == .dark ? attribution.darkMarkURL : attribution.lightMarkURL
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
		attribution != nil
	}

	public var body: some View {
		ZStack {
			if let markURL, let attribution {
				content(markURL: markURL, legalPageURL: attribution.legalPageURL)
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

private extension WeatherConditions {
	// swiftlint:disable:next force_unwrapping
	static let previewAttribution = WeatherAttributionInfo(
		lightMarkURL: URL(string: "https://example.com/light-mark.png")!,
		darkMarkURL: URL(string: "https://example.com/dark-mark.png")!,
		legalPageURL: URL(string: "https://example.com/legal")!
	)

	static let clear = WeatherConditions(
		cloudCover: 0,
		temperature: Measurement(value: 24, unit: .celsius),
		attribution: previewAttribution
	)

	static let overcast = WeatherConditions(
		cloudCover: 1,
		temperature: Measurement(value: 3, unit: .celsius),
		attribution: previewAttribution
	)
}

#Preview("Clear, bright sky") {
	WeatherIndicatorView(conditions: .clear)
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(Color(red: 1, green: 0.92, blue: 0.68))
		.environment(\.colorScheme, .light)
}

#Preview("Overcast, dark sky") {
	WeatherIndicatorView(conditions: .overcast)
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(Color(red: 0.05, green: 0.05, blue: 0.12))
		.environment(\.colorScheme, .dark)
}

#Preview("No conditions — renders nothing") {
	WeatherIndicatorView(conditions: nil)
}
