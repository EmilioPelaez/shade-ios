import SwiftUI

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
