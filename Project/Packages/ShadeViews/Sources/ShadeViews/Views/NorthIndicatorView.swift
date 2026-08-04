import SwiftUI

public struct NorthIndicatorView: View {
	@ScaledMetric private var arrowWidth: CGFloat = 20
	@ScaledMetric private var arrowHeight: CGFloat = 36
	@ScaledMetric private var spacing: CGFloat = 7

	public init() {}

	public var body: some View {
		VStack(spacing: spacing) {
			Text("N")
				.font(.footnote.weight(.bold))
				.foregroundStyle(.primary)

			NorthArrow()
				.fill(.red)
				.frame(width: arrowWidth, height: arrowHeight)
		}
		.accessibilityElement(children: .ignore)
		.accessibilityLabel("North")
	}
}

#Preview("Light sky") {
	NorthIndicatorView()
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(Color(red: 1, green: 0.92, blue: 0.68))
		.environment(\.colorScheme, .light)
}

#Preview("Dark sky") {
	NorthIndicatorView()
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(Color(red: 0.05, green: 0.05, blue: 0.12))
		.environment(\.colorScheme, .dark)
}

#Preview("Squared and rotated by its caller") {
	NorthIndicatorView()
		.squarize()
		.rotationEffect(.degrees(120))
}

#Preview("Accessibility XXXL") {
	NorthIndicatorView()
		.environment(\.dynamicTypeSize, .accessibility5)
}
