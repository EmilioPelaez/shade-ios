import WidgetKit
import CoreLocation
import Location

extension ShadeWidget {
	struct Provider: TimelineProvider {
		static let step: TimeInterval = 15 * 60
		static let entryCount = 16
		static let retryInterval: TimeInterval = 15 * 60
		
		static let locationErrorReason = "Couldn't get your location"
		
		func placeholder(in context: Context) -> ShadeWidget.Entry {
			.representative
		}
		
		func getSnapshot(in context: Context, completion: @escaping (ShadeWidget.Entry) -> Void) {
			guard !context.isPreview else { return completion(.representative) }
			
			Task {
				guard let coordinate = await currentCoordinate() else {
					return completion(ShadeWidget.Entry(date: .now, content: .error(reason: Self.locationErrorReason)))
				}
				completion(ShadeWidget.Entry(date: .now, coordinate: coordinate))
			}
		}
		
		func getTimeline(in context: Context, completion: @escaping (Timeline<ShadeWidget.Entry>) -> Void) {
			Task {
				guard let coordinate = await currentCoordinate() else {
					let entry = ShadeWidget.Entry(date: .now, content: .error(reason: Self.locationErrorReason))
					
					return completion(Timeline(entries: [entry], policy: .after(.now + Self.retryInterval)))
				}
				
				let entries = (0 ..< Self.entryCount).map { step in
					ShadeWidget.Entry(date: .now + Double(step) * Self.step, coordinate: coordinate)
				}
				
				completion(Timeline(entries: entries, policy: .atEnd))
			}
		}
		
		@MainActor
		private func currentCoordinate() async -> CLLocationCoordinate2D? {
			await LocationManager().getLocation()?.coordinate
		}
	}
}
