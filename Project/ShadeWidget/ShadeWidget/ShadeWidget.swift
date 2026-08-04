import WidgetKit
import SwiftUI
import Models

struct ShadeWidget: Widget {
	let kind: String = "ShadeWidget"

	var body: some WidgetConfiguration {
		StaticConfiguration(kind: kind, provider: ShadeWidget.Provider()) { entry in
			ShadeWidget.EntryView(entry: entry)
		}
		.configurationDisplayName("Shade")
		.description("The shadow a one metre post is casting right now.")
		.supportedFamilies([.systemSmall])
	}
}

#Preview(as: .systemSmall) {
	ShadeWidget()
} timeline: {
	ShadeWidget.Entry.representative
	ShadeWidget.Entry(date: .now, content: .sunPosition(SolarPosition(elevation: 8, azimuth: 260)))
	ShadeWidget.Entry(date: .now, content: .error(reason: ShadeWidget.Provider.locationErrorReason))
}
