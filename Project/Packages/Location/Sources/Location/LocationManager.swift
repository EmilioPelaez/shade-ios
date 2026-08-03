import CoreLocation
import Observation

@MainActor
@Observable
public class LocationManager: NSObject {

	public private(set) var location: CLLocation?

	let locationManager = CLLocationManager()

	/// Whether updates have been asked for. `start()` is typically called while
	/// authorization is still undetermined, so the request has to be replayed
	/// once the user answers the prompt.
	private var isUpdating = false
	/// Resumed by the delegate, whichever way the single request resolves.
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

	/// A single fix, for callers with no view to keep alive — a widget extension
	/// is woken, asked for a timeline, and torn down, so there is nothing to
	/// stream into.
	///
	/// Returns `nil` rather than throwing when location is unavailable: every
	/// caller's fallback is the same, and a widget has no way to report an error.
	public func getLocation(maximumAge: TimeInterval = 300) async -> CLLocation? {
		guard isAuthorized else { return nil }

		// A recent enough fix is worth more than the seconds a fresh one costs,
		// and extensions are on a short leash.
		if let cached = locationManager.location, -cached.timestamp.timeIntervalSinceNow < maximumAge {
			return cached
		}

		// A second caller arriving mid-flight abandons the first rather than
		// leaking it; `requestLocation` only ever reports once.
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

	/// Without this a failed `requestLocation` would leave the continuation
	/// suspended forever, hanging whatever awaited it.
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
