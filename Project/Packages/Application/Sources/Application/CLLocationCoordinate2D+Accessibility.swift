import CoreLocation

extension CLLocationCoordinate2D {
	/// Spoken form of the coordinate, for assistive technologies. The UI shows no
	/// coordinates, so this is the only place the selected point is described.
	var accessibilityDescription: String {
		let latitude = String(format: "%.2f degrees %@", abs(self.latitude), self.latitude < 0 ? "south" : "north")
		let longitude = String(format: "%.2f degrees %@", abs(self.longitude), self.longitude < 0 ? "west" : "east")

		return "\(latitude), \(longitude)"
	}
}
