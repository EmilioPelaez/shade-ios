import CoreLocation
import Location
import SwiftUI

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

	private var activeCoordinate: CLLocationCoordinate2D? {
		guard isEnabled else { return nil }
		return location?.coordinate
	}

	/// `CLLocationCoordinate2D` is neither `Equatable` nor `Hashable`, so the task
	/// is keyed on a derived value. Rounded to roughly five kilometres so a drifting
	/// fix doesn't restart the task on every update.
	private var fetchKey: String? {
		guard let coordinate = activeCoordinate else { return nil }

		let latitude = (coordinate.latitude / 0.05).rounded()
		let longitude = (coordinate.longitude / 0.05).rounded()

		return "\(latitude),\(longitude)"
	}
}

public extension View {
	func weatherProvider() -> some View {
		modifier(WeatherProviderViewModifier())
	}
}
