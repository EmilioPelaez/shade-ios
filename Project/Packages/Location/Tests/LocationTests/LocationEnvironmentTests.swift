import Testing
import SwiftUI
import CoreLocation
@testable import Location

@MainActor
struct LocationEnvironmentTests {
	@Test
	func defaultsToNoLocation() {
		#expect(EnvironmentValues().location == nil)
	}

	@Test
	func carriesAnInjectedLocation() {
		var values = EnvironmentValues()
		values.location = CLLocation(latitude: 51.5074, longitude: -0.1278)

		let coordinate = values.location?.coordinate

		#expect(abs((coordinate?.latitude ?? 0) - 51.5074) < 0.000_1)
		#expect(abs((coordinate?.longitude ?? 0) + 0.1278) < 0.000_1)
	}

	@Test
	func defaultRequestDoesNothing() {
		EnvironmentValues().requestLocation()
	}

	@Test
	func carriesAnInjectedRequest() {
		var requested = false
		var values = EnvironmentValues()
		values.requestLocation = RequestLocationAction { requested = true }

		values.requestLocation()

		#expect(requested)
	}
}
