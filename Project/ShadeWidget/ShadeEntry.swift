//
//  ShadeEntry.swift
//  ShadeWidget
//
//  Created by Emilio Peláez on 03/08/2026.
//

import WidgetKit
import CoreLocation
import Logic
import Models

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
