import CoreLocation
import Observation

@MainActor
@Observable
public class LocationManager: NSObject {

	public private(set) var location: CLLocation?

	let locationManager = CLLocationManager()

	private var isUpdating = false
	private var oneShotContinuation: CheckedContinuation<CLLocation?, Never>?

	override public init() {
		super.init()

		self.location = locationManager.location

		locationManager.delegate = self
		locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
	}

	public var isAuthorized: Bool {
		switch locationManager.authorizationStatus {
		case .authorizedWhenInUse, .authorizedAlways: true
		default: false
		}
	}

	public func getLocation(maximumAge: TimeInterval = 300) async -> CLLocation? {
		guard isAuthorized else { return nil }

		if let cached = locationManager.location, -cached.timestamp.timeIntervalSinceNow < maximumAge {
			return cached
		}

		oneShotContinuation?.resume(returning: nil)

		return await withCheckedContinuation { continuation in
			oneShotContinuation = continuation
			locationManager.requestLocation()
		}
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

	private func finishOneShot(with location: CLLocation?) {
		oneShotContinuation?.resume(returning: location)
		oneShotContinuation = nil
	}

}

extension LocationManager: CLLocationManagerDelegate {
	nonisolated public func locationManager(_: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
		guard let lastLocation = locations.last else { return }
		Task { @MainActor [self] in
			self.location = lastLocation
			self.finishOneShot(with: lastLocation)
		}
	}

	nonisolated public func locationManager(_: CLLocationManager, didFailWithError _: Error) {
		Task { @MainActor [self] in
			self.finishOneShot(with: nil)
		}
	}

	nonisolated public func locationManagerDidChangeAuthorization(_: CLLocationManager) {
		Task { @MainActor [self] in
			self.startIfAuthorized()
		}
	}
}
