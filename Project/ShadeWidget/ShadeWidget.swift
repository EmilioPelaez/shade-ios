//
//  ShadeWidget.swift
//  ShadeWidget
//
//  Created by Emilio Peláez on 03/08/2026.
//

import WidgetKit
import SwiftUI
import Models

/// `StaticConfiguration` because there is nothing to configure. An
/// `AppIntentConfiguration` with no parameters still offers an Edit Widget
/// affordance that opens an empty sheet. Reinstate one if the location ever
/// becomes user-selectable.
struct ShadeWidget: Widget {
	let kind: String = "ShadeWidget"

	var body: some WidgetConfiguration {
		StaticConfiguration(kind: kind, provider: Provider()) { entry in
			ShadeWidgetEntryView(entry: entry)
		}
		.configurationDisplayName("Shade")
		.description("The shadow a one metre post is casting right now.")
		.supportedFamilies([.systemSmall])
	}
}

#Preview(as: .systemSmall) {
	ShadeWidget()
} timeline: {
	ShadeEntry.representative
	ShadeEntry(date: .now, content: .sunPosition(SolarPosition(elevation: 8, azimuth: 260)))
	ShadeEntry(date: .now, content: .error(reason: Provider.locationErrorReason))
}
