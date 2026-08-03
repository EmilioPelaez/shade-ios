import CoreLocation
import Location
import SwiftUI

/// Fetching is opt-in. WeatherKit bills per request and only the current place
/// has current conditions, so rather than the provider guessing when its data
/// is wanted, whatever is on screen says so through `\.enableWeather` and
/// `\.disableWeather`.
struct WeatherProviderViewModifier: ViewModifier {
	@Environment(\.location) private var location

	@State private var weatherManager = WeatherManager()
	@State private var isEnabled = false

	func body(content: Content) -> some View {
		content
			.task(id: fetchKey) {
				guard let coordinate = activeCoordinate else { return }
				await weatherManager.refresh(for: coordinate)
			}
			.environment(\.weather, weatherManager.conditions)
			.environment(\.enableWeather, WeatherFetchToggle { isEnabled = true })
			.environment(\.disableWeather, WeatherFetchToggle { isEnabled = false })
	}

	/// Nil whenever there is nothing to fetch: either nobody has asked for
	/// weather, or Core Location hasn't produced a fix yet.
	private var activeCoordinate: CLLocationCoordinate2D? {
		guard isEnabled else { return nil }
		return location?.coordinate
	}

	/// `CLLocationCoordinate2D` is neither `Equatable` nor `Hashable`, so the task
	/// is keyed on a derived value. Rounded to roughly five kilometres so a
	/// drifting fix doesn't restart the task on every update — the manager's own
	/// policy is the second line of defence, this one just stops SwiftUI starting
	/// work in the first place. Going nil on disable also cancels a fetch that is
	/// already in flight.
	private var fetchKey: String? {
		guard let coordinate = activeCoordinate else { return nil }

		let latitude = (coordinate.latitude / 0.05).rounded()
		let longitude = (coordinate.longitude / 0.05).rounded()

		return "\(latitude),\(longitude)"
	}
}

public extension View {
	/// Install above anything that reads `\.weather`, and below whatever provides
	/// `\.location` — the provider follows the current location, not a chosen one.
	func weatherProvider() -> some View {
		modifier(WeatherProviderViewModifier())
	}
}
