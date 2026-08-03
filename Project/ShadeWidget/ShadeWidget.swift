//
//  ShadeWidget.swift
//  ShadeWidget
//
//  Created by Emilio Peláez on 03/08/2026.
//

import WidgetKit
import SwiftUI
import CoreLocation
import Location
import Logic
import Models
import ShadeViews

struct Provider: TimelineProvider {
	/// The shadow moves slowly enough that a quarter hour still reads as smooth,
	/// and WidgetKit won't refresh much faster than this anyway.
	static let step: TimeInterval = 15 * 60
	static let entryCount = 16
	/// How long to wait before trying again after a failed fix, rather than
	/// leaving the message on screen until something else happens to reload.
	static let retryInterval: TimeInterval = 15 * 60

	func placeholder(in context: Context) -> ShadeEntry {
		.representative
	}

	func getSnapshot(in context: Context, completion: @escaping (ShadeEntry) -> Void) {
		// The gallery shows this before the widget is added, so it gets the same
		// staged sun as the placeholder rather than whatever the sky is doing.
		guard !context.isPreview else { return completion(.representative) }

		Task {
			guard let coordinate = await currentCoordinate() else {
				return completion(ShadeEntry(date: .now, content: .error(reason: Self.locationErrorReason)))
			}
			completion(ShadeEntry(date: .now, coordinate: coordinate))
		}
	}

	/// Four hours of entries from one location fix. The sun's position is a pure
	/// function of time and place, so everything after the fix is arithmetic —
	/// nothing to fetch, and no reason to wake the extension in between.
	func getTimeline(in context: Context, completion: @escaping (Timeline<ShadeEntry>) -> Void) {
		Task {
			guard let coordinate = await currentCoordinate() else {
				// A single entry and an explicit retry: without a location there is
				// nothing to extrapolate, so there's no timeline to lay out.
				let entry = ShadeEntry(date: .now, content: .error(reason: Self.locationErrorReason))

				return completion(Timeline(entries: [entry], policy: .after(.now + Self.retryInterval)))
			}

			let entries = (0 ..< Self.entryCount).map { step in
				ShadeEntry(date: .now + Double(step) * Self.step, coordinate: coordinate)
			}

			completion(Timeline(entries: entries, policy: .atEnd))
		}
	}

	static let locationErrorReason = "Couldn't get your location"

	/// One shot rather than a stream: the extension is woken, asked, and torn
	/// down, so there's nothing to keep a subscription alive for. Authorization
	/// comes from the containing app, and `NSWidgetWantsLocation` in this
	/// target's Info.plist is what lets the extension inherit it.
	@MainActor
	private func currentCoordinate() async -> CLLocationCoordinate2D? {
		await LocationManager().getLocation()?.coordinate
	}
}

struct ShadeEntry: TimelineEntry {
	/// Either there's a sun to draw or there's a reason there isn't. Falling back
	/// to a default coordinate instead would render a plausible shadow for a place
	/// the user isn't, which is worse than saying nothing.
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

	/// A staged mid-morning sun, high enough to cast a clear diagonal shadow.
	///
	/// The real position at this instant would do for a placeholder only by luck:
	/// at night there is no shadow at all, and at noon barely one, so the gallery
	/// would show an empty square and say nothing about what the widget is for.
	static var representative: ShadeEntry {
		ShadeEntry(date: .now, content: .sunPosition(SolarPosition(elevation: 32, azimuth: 125)))
	}
}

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
