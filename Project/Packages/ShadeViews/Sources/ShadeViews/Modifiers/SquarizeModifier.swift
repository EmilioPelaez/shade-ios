import SwiftUI
import UIToolKit

struct SquarizeModifier: ViewModifier {
	@State private var size: CGSize = .zero

	var side: CGFloat? {
		let longest = max(size.width, size.height)
		return longest > 0 ? longest : nil
	}

	func body(content: Content) -> some View {
		content
			.storeSize(in: $size)
			.frame(width: side, height: side)
	}
}

public extension View {
	/// Squares off this view, using its longest side.
	func squarize() -> some View {
		modifier(SquarizeModifier())
	}
}

#Preview("Wide content") {
	Text("Wider than it is tall")
		.squarize()
		.border(.red)
}

#Preview("Tall content") {
	VStack {
		Text("One")
		Text("Two")
		Text("Three")
	}
	.squarize()
	.border(.red)
}
