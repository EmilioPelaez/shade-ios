import SwiftUI

public extension ColorScheme {
	/// Anything below this luminance reads as a dark background.
	static let darkLuminanceThreshold = 0.5

	/// The scheme that goes with a background of the given luminance: a dark
	/// background calls for the dark scheme.
	nonisolated static func contrasting(forLuminance luminance: Double) -> ColorScheme {
		luminance < darkLuminanceThreshold ? .dark : .light
	}

	/// A color that stays legible when drawn over a background of this scheme.
	var contrastingColor: Color {
		self == .dark ? .white : .black
	}
}
