import SwiftUI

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
	func onContrastingColorChange(perform action: @escaping (Color) -> Void) -> some View {
		onPreferenceChange(ContrastingColorPreferenceKey.self, perform: action)
	}
}
