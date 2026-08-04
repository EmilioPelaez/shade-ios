import WidgetKit
import CoreLocation
import Logic
import Models

extension ShadeWidget {
	struct Entry: TimelineEntry {
		enum Content {
			case sunPosition(SolarPosition)
			case error(reason: String)
		}
		
		let date: Date
		let content: Content
		
		init(date: Date, content: Content) {
			self.date = date
			self.content = content
		}
		
		init(date: Date, coordinate: CLLocationCoordinate2D) {
			self.date = date
			content = .sunPosition(ShadeCalculator.calculateSolarPosition(location: coordinate, date: date))
		}
		
		static var representative: Self {
			.init(date: .now, content: .sunPosition(SolarPosition(elevation: 32, azimuth: 125)))
		}
	}
}
