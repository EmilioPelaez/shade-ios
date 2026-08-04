import SwiftUI

struct ControlButtonStyle: PrimitiveButtonStyle {
	var selected: Bool = false

	func makeBody(configuration: Configuration) -> some View {
		styledButton(configuration)
			.accessibilityAddTraits(selected ? [.isSelected] : [])
	}

	@ViewBuilder
	private func styledButton(_ configuration: Configuration) -> some View {
		if selected {
			Button(configuration)
				.buttonStyle(.glassProminent)
				.tint(.blue)
		} else {
			Button(configuration)
				.buttonStyle(.glass)
		}
	}
}

extension PrimitiveButtonStyle where Self == ControlButtonStyle {
	static func control(selected: Bool = false) -> ControlButtonStyle {
		ControlButtonStyle(selected: selected)
	}
}
