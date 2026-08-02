import Combine
import CoreLocation

@MainActor
public class LocationManager: NSObject, ObservableObject {

	@Published public private(set) var location: CLLocation?

	let locationManager = CLLocationManager()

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
		locationManager.startUpdatingLocation()
	}

	func stop() {
		locationManager.stopUpdatingLocation()
	}

}

extension LocationManager: CLLocationManagerDelegate {
	nonisolated public func locationManager(_: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
		guard let lastLocation = locations.last else { return }
		Task { @MainActor [self] in
			self.location = lastLocation
		}
	}
}
