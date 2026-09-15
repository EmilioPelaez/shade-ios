import CoreLocation
import Observation
import SwiftUI

@MainActor
@Observable
public class LocationManager: NSObject {

	public private(set) var location: CLLocation?
	public private(set) var heading: Angle?
	public private(set) var authorization: LocationAuthorization

	let locationManager = CLLocationManager()

	private var isUpdating = false
	private var isUpdatingHeading = false
	private var oneShotContinuation: CheckedContinuation<CLLocation?, Never>?

	override public init() {
		authorization = .notDetermined

		super.init()

		self.location = locationManager.location
		self.authorization = LocationAuthorization(locationManager.authorizationStatus)

		locationManager.delegate = self
		locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
	}

	public var isAuthorized: Bool {
		authorization == .authorized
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

	func startHeading() {
		isUpdatingHeading = true
		startHeadingIfAvailable()
	}

	func stopHeading() {
		isUpdatingHeading = false
		heading = nil
		#if os(iOS)
		locationManager.stopUpdatingHeading()
		#endif
	}

	private func startHeadingIfAvailable() {
		#if os(iOS)
		guard isUpdatingHeading, CLLocationManager.headingAvailable() else { return }
		locationManager.startUpdatingHeading()
		#endif
	}

	private func startIfAuthorized() {
		guard isUpdating, isAuthorized else { return }
		locationManager.startUpdatingLocation()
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

	#if os(iOS)
	nonisolated public func locationManager(_: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
		let reading = newHeading.usableHeading

		Task { @MainActor [self] in
			self.heading = reading
		}
	}
	#endif

	nonisolated public func locationManager(_: CLLocationManager, didFailWithError _: Error) {
		Task { @MainActor [self] in
			self.finishOneShot(with: nil)
		}
	}

	nonisolated public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
		let authorization = LocationAuthorization(manager.authorizationStatus)

		Task { @MainActor [self] in
			self.authorization = authorization
			self.startIfAuthorized()
		}
	}
}
