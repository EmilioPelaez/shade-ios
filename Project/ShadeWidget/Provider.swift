//
//  Provider.swift
//  ShadeWidget
//
//  Created by Emilio Peláez on 03/08/2026.
//

import WidgetKit
import CoreLocation
import Location

struct Provider: TimelineProvider {
	/// The shadow moves slowly enough that a quarter hour still reads as smooth,
	/// and WidgetKit won't refresh much faster than this anyway.
	static let step: TimeInterval = 15 * 60
	static let entryCount = 16
	/// How long to wait before trying again after a failed fix, rather than
	/// leaving the message on screen until something else happens to reload.
	static let retryInterval: TimeInterval = 15 * 60

	static let locationErrorReason = "Couldn't get your location"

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

	/// One shot rather than a stream: the extension is woken, asked, and torn
	/// down, so there's nothing to keep a subscription alive for. Authorization
	/// comes from the containing app, and `NSWidgetWantsLocation` in this
	/// target's Info.plist is what lets the extension inherit it.
	@MainActor
	private func currentCoordinate() async -> CLLocationCoordinate2D? {
		await LocationManager().getLocation()?.coordinate
	}
}
