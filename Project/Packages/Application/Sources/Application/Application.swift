import SwiftUI
import Location
import Weather

public struct Application: View {
	public init() {}

	public var body: some View {
		ShadeSizeScreen()
//			.weatherProvider()
			.locationProvider()
			.dynamicTypeSize(...DynamicTypeSize.xxxLarge)
	}
}
