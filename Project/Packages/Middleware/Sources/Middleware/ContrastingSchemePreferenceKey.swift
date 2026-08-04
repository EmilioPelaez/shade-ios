import SwiftUI

/// The color scheme that suits whatever is currently being displayed, so chrome
/// drawn on top of it can stay legible.
public struct ContrastingSchemePreferenceKey: PreferenceKey {
	public static let defaultValue: ColorScheme = .light

	public static func reduce(value: inout ColorScheme, nextValue: () -> ColorScheme) {
		value = nextValue()
	}
}

public extension View {
	func contrastingScheme(_ scheme: ColorScheme) -> some View {
		preference(key: ContrastingSchemePreferenceKey.self, value: scheme)
	}

	func contrastingScheme(forLuminance luminance: Double) -> some View {
		contrastingScheme(.contrasting(forLuminance: luminance))
	}

	func onContrastingSchemeChange(perform action: @escaping (ColorScheme) -> Void) -> some View {
		onPreferenceChange(ContrastingSchemePreferenceKey.self, perform: action)
	}
}
