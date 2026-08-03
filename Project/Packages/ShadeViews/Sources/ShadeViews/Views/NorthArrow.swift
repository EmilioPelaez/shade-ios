import SwiftUI

/// An upward arrow with a notched base, the conventional north marker on a map.
struct NorthArrow: Shape {
	/// How far the notch cuts into the base, as a fraction of the height.
	var notch: CGFloat = 0.28

	func path(in rect: CGRect) -> Path {
		var path = Path()
		path.move(to: CGPoint(x: rect.midX, y: rect.minY))
		path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
		path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - rect.height * notch))
		path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
		path.closeSubpath()

		return path
	}
}

#Preview {
	NorthArrow()
		.fill(.red)
		.frame(width: 60, height: 84)
}
