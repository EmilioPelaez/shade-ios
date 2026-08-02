import SwiftUI
import Models
import Logic

public struct TimeOfDayBackground: View {
	let solarPosition: SolarPosition?

	public init(solarPosition: SolarPosition?) {
		self.solarPosition = solarPosition
	}

	public var body: some View {
		Group {
			if let position = solarPosition {
				SunIntensity.backgroundColor(for: position)
			} else {
				Color.white
			}
		}
		.ignoresSafeArea()
	}
}

#Preview {
	VStack(spacing: 0) {
		// Night
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: -30, azimuth: 0))
			.overlay(Text("Night").font(.caption).foregroundStyle(.white).padding(4))

		// Dawn
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 5, azimuth: 90))
			.overlay(Text("Dawn").font(.caption).foregroundStyle(.white).padding(4))

		// Early Morning
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 15, azimuth: 110))
			.overlay(Text("Early Morning").font(.caption).foregroundStyle(.white).padding(4))

		// Morning
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 30, azimuth: 130))
			.overlay(Text("Morning").font(.caption).foregroundStyle(.white).padding(4))

		// Noon
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 65, azimuth: 180))
			.overlay(Text("Noon").font(.caption).foregroundStyle(.white).padding(4))

		// Afternoon
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 40, azimuth: 220))
			.overlay(Text("Afternoon").font(.caption).foregroundStyle(.white).padding(4))

		// Late Afternoon
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 20, azimuth: 250))
			.overlay(Text("Late Afternoon").font(.caption).foregroundStyle(.white).padding(4))

		// Dusk
		TimeOfDayBackground(solarPosition: SolarPosition(elevation: 5, azimuth: 270))
			.overlay(Text("Dusk").font(.caption).foregroundStyle(.white).padding(4))
	}
	.frame(height: 600)
}
