import SwiftUI
import Location
import Weather

public struct Application: View {
	public init() {}

	public var body: some View {
		ShadeSizeScreen()
			// Between the two: inside the location provider so it can read the fix,
			// outside the screen so the screen can read the weather. Both directions
			// matter — environment only flows down.
			.weatherProvider()
			.locationProvider()
			// The screen is a fixed, non-scrolling layout of controls around a
			// visualization, which the accessibility sizes break outright rather
			// than merely crowd. Capping app-wide is a deliberate trade: everything
			// below xxxLarge still scales normally.
			.dynamicTypeSize(...DynamicTypeSize.xxxLarge)
	}
}
