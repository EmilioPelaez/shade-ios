import SwiftUI

/// The north marker. The shadow visualization is drawn north-up, so this is a
/// fixed reference rather than something that follows the device heading.
///
/// Colors are deliberately literal rather than semantic: this sits directly on
/// the sky gradient, which runs from near-black at night to pale yellow at noon,
/// so an adaptive tint would disappear at one end or the other.
public struct NorthIndicatorView: View {
	@ScaledMetric private var arrowWidth: CGFloat = 20
	@ScaledMetric private var arrowHeight: CGFloat = 36
	@ScaledMetric private var badgeSize: CGFloat = 22
	@ScaledMetric private var spacing: CGFloat = 7

	public init() {}

	public var body: some View {
		VStack(spacing: spacing) {
			northBadge

			NorthArrow()
				.fill(.red)
				.frame(width: arrowWidth, height: arrowHeight)
		}
		// Without this the badge reads as the bare letter "N" and the arrow, being
		// a Shape, isn't announced at all.
		.accessibilityElement(children: .ignore)
		.accessibilityLabel("North")
	}

	private var northBadge: some View {
		Text("N")
			.font(.footnote.weight(.bold))
			.foregroundStyle(.black)
			.frame(width: badgeSize, height: badgeSize)
			.background(.white, in: .circle)
	}
}

#Preview("Default") {
	NorthIndicatorView()
}

#Preview("Accessibility XXXL") {
	NorthIndicatorView()
		.environment(\.dynamicTypeSize, .accessibility5)
}
