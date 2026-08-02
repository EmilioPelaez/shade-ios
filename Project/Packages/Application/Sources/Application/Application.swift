import SwiftUI
import Location

public struct Application: View {
	public init() {}

	public var body: some View {
		ShadeSizeScreen()
			.locationProvider()
	}
}
