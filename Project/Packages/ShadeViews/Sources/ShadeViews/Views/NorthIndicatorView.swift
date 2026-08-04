import SwiftUI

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
