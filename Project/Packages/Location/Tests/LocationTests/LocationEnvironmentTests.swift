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
	func defaultsToUndeterminedAuthorization() {
		#expect(EnvironmentValues().locationAuthorization == .notDetermined)
	}

	@Test
	func carriesAnInjectedAuthorization() {
		var values = EnvironmentValues()
		values.locationAuthorization = .denied

		#expect(values.locationAuthorization == .denied)
	}

	@Test
	func mapsCoreLocationStatuses() {
		#expect(LocationAuthorization(.notDetermined) == .notDetermined)
		#expect(LocationAuthorization(.denied) == .denied)
		#expect(LocationAuthorization(.restricted) == .denied)
		#expect(LocationAuthorization(.authorizedAlways) == .authorized)
		#if os(iOS)
		#expect(LocationAuthorization(.authorizedWhenInUse) == .authorized)
		#endif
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

	@Test
	func defaultsToNoHeading() {
		#expect(EnvironmentValues().heading == nil)
	}

	@Test
	func carriesAnInjectedHeading() {
		var values = EnvironmentValues()
		values.heading = .degrees(275)

		#expect(values.heading == .degrees(275))
	}

	@Test
	func defaultHeadingTogglesDoNothing() {
		EnvironmentValues().enableHeading()
		EnvironmentValues().disableHeading()
	}

	@Test
	func carriesInjectedHeadingToggles() {
		var isEnabled = false
		var values = EnvironmentValues()
		values.enableHeading = HeadingToggle { isEnabled = true }
		values.disableHeading = HeadingToggle { isEnabled = false }

		values.enableHeading()
		#expect(isEnabled)

		values.disableHeading()
		#expect(!isEnabled)
	}
}
