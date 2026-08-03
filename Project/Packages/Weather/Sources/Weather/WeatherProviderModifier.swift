import CoreLocation
import SwiftUI

struct WeatherProviderViewModifier: ViewModifier {
	let coordinate: CLLocationCoordinate2D?

	@State private var weatherManager = WeatherManager()

	func body(content: Content) -> some View {
		content
			.task(id: fetchKey) {
				guard let coordinate else { return }
				await weatherManager.refresh(for: coordinate)
			}
			.environment(\.weather, weatherManager.conditions)
	}

	/// `CLLocationCoordinate2D` is neither `Equatable` nor `Hashable`, so the task
	/// is keyed on a derived value. Rounded to roughly five kilometres so a
	/// drifting fix doesn't restart the task on every update — the manager's own
	/// policy is the second line of defence, this one just stops SwiftUI starting
	/// work in the first place.
	private var fetchKey: String? {
		guard let coordinate else { return nil }

		let latitude = (coordinate.latitude / 0.05).rounded()
		let longitude = (coordinate.longitude / 0.05).rounded()

		return "\(latitude),\(longitude)"
	}
}

public extension View {
	func weatherProvider(for coordinate: CLLocationCoordinate2D?) -> some View {
		modifier(WeatherProviderViewModifier(coordinate: coordinate))
	}
}
