import SwiftUI

/// The style shared by the controls in the bottom chrome: a glass capsule that
/// fills in when it represents the active choice.
///
/// This is a `PrimitiveButtonStyle` rather than a `ButtonStyle` so it can defer
/// to the system glass styles, which are themselves primitive styles.
struct ControlButtonStyle: PrimitiveButtonStyle {
	var selected: Bool = false

	@ViewBuilder
	func makeBody(configuration: Configuration) -> some View {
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
