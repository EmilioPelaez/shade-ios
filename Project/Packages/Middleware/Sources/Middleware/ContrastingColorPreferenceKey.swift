import SwiftUI

/// A color that reads clearly against whatever the sky is doing right now.
///
/// Published upward rather than injected downward because the sky is computed
/// inside the screen, from a location and a time the screen owns — anything
/// wrapping it can read this to match, without recomputing the sun.
public struct ContrastingColorPreferenceKey: PreferenceKey {
	public static let defaultValue: Color = .primary

	public static func reduce(value: inout Color, nextValue: () -> Color) {
		value = nextValue()
	}
}

public extension View {
	/// Reads the color that contrasts the sky currently on screen.
	func onContrastingColorChange(perform action: @escaping (Color) -> Void) -> some View {
		onPreferenceChange(ContrastingColorPreferenceKey.self, perform: action)
	}
}
