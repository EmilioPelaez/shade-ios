//
//  ShadeWidgetEntryView.swift
//  ShadeWidget
//
//  Created by Emilio Peláez on 03/08/2026.
//

import WidgetKit
import SwiftUI
import Models
import ShadeViews

struct ShadeWidgetEntryView: View {
	var entry: Provider.Entry

	var body: some View {
		switch entry.content {
		case let .sunPosition(position):
			shade(for: position)
		case let .error(reason):
			message(reason)
		}
	}

	private func shade(for position: SolarPosition) -> some View {
		ShadeSizeView(
			shadeSize: .calculate(from: position),
			sunElevation: position.elevation,
			// Half rather than the app's third: a small widget is a fraction of the
			// screen, and the post has to stay legible at that size.
			postWidthFraction: 0.5
		)
		.containerBackground(for: .widget) {
			// The same sky as the app, so the widget reads as a window onto it.
			// Flat rather than a gradient: at widget size there isn't the height
			// for a sweep to be legible.
			TimeOfDayBackground(top: position, bottom: position)
		}
	}

	private func message(_ reason: String) -> some View {
		VStack(spacing: 8) {
			Image(systemName: "location.slash")
				.font(.title3)

			Text(reason)
				.font(.caption)
				.multilineTextAlignment(.center)
				// The smallest family is narrow, and a clipped explanation explains
				// nothing.
				.minimumScaleFactor(0.8)
		}
		.foregroundStyle(.secondary)
		.padding()
		.containerBackground(.fill.tertiary, for: .widget)
	}
}
