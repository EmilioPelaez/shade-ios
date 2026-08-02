import SwiftUI
import Location

public struct Application: View {
	public init() {}

	public var body: some View {
		ShadeSizeScreen()
			.locationProvider()
			// The screen is a fixed, non-scrolling layout of controls around a
			// visualization, which the accessibility sizes break outright rather
			// than merely crowd. Capping app-wide is a deliberate trade: everything
			// below xxxLarge still scales normally.
			.dynamicTypeSize(...DynamicTypeSize.xxxLarge)
	}
}
