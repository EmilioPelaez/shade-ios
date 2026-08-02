import Combine
import CoreLocation

@MainActor
public class LocationManager: NSObject, ObservableObject {

	@Published public private(set) var location: CLLocation?

	let locationManager = CLLocationManager()

	/// Whether updates have been asked for. `start()` is typically called while
	/// authorization is still undetermined, so the request has to be replayed
	/// once the user answers the prompt.
	private var isUpdating = false

	override public init() {
		super.init()

		self.location = locationManager.location

		locationManager.delegate = self
		locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
	}

	func requestAuthorization() {
		locationManager.requestWhenInUseAuthorization()
	}

	func start() {
		isUpdating = true
		startIfAuthorized()
	}

	func stop() {
		isUpdating = false
		locationManager.stopUpdatingLocation()
	}

	private func startIfAuthorized() {
		guard isUpdating else { return }

		switch locationManager.authorizationStatus {
		case .authorizedWhenInUse, .authorizedAlways:
			locationManager.startUpdatingLocation()
		default:
			break
		}
	}

}

extension LocationManager: CLLocationManagerDelegate {
	nonisolated public func locationManager(_: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
		guard let lastLocation = locations.last else { return }
		Task { @MainActor [self] in
			self.location = lastLocation
		}
	}

	nonisolated public func locationManagerDidChangeAuthorization(_: CLLocationManager) {
		Task { @MainActor [self] in
			self.startIfAuthorized()
		}
	}
}
