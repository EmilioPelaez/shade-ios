import WidgetKit
import SwiftUI
import Models
import ShadeViews

extension ShadeWidget {
	struct EntryView: View {
		var entry: ShadeWidget.Entry
		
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
				postWidthFraction: 0.5
			)
			.containerBackground(for: .widget) {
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
					.minimumScaleFactor(0.8)
			}
			.foregroundStyle(.secondary)
			.padding()
			.containerBackground(.fill.tertiary, for: .widget)
		}
	}
}
