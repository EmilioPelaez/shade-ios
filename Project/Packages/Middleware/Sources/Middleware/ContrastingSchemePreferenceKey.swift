import SwiftUI

/// The color scheme that suits whatever is currently being displayed, so chrome
/// drawn on top of it can stay legible.
/// Optional so that siblings which never set it — overlays, insets, the shade
/// itself — don't reduce their default on top of the value the sky published.
public struct ContrastingSchemePreferenceKey: PreferenceKey {
	public static let defaultValue: ColorScheme? = nil

	public static func reduce(value: inout ColorScheme?, nextValue: () -> ColorScheme?) {
		value = nextValue() ?? value
	}
}

public extension View {
	func contrastingScheme(_ scheme: ColorScheme) -> some View {
		preference(key: ContrastingSchemePreferenceKey.self, value: scheme)
	}

	func contrastingScheme(forLuminance luminance: Double) -> some View {
		contrastingScheme(.contrasting(forLuminance: luminance))
	}

	/// Falls back to the light scheme while nothing is publishing one.
	func onContrastingSchemeChange(perform action: @escaping (ColorScheme) -> Void) -> some View {
		onPreferenceChange(ContrastingSchemePreferenceKey.self) { action($0 ?? .light) }
	}
}
