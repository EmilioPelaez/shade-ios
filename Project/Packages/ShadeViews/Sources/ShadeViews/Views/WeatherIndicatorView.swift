import Pow
import SwiftUI
import UIToolKit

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
