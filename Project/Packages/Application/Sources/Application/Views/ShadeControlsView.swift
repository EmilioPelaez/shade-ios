import SwiftUI
import Location
import UIToolKit

struct ShadeControlsView: View {
	let selectLocation: () -> Void

	@AppStorage(UserDefaults.Key.IsNow) private var isNow = true
	@AppStorage(UserDefaults.Key.IsHere) private var isHere = true
	@AppStorage(UserDefaults.Key.PickedDate) private var pickedDate = Date.now

	@State private var showDatePicker = false
	@State private var showTimePicker = false

	@Environment(\.requestLocation) private var requestLocation

	var pickedDateBinding: Binding<Date> {
		Binding(get: { pickedDate }, set: { newValue in
			guard newValue != pickedDate else { return }
			pickedDate = newValue
			isNow = false
		})
	}

	var body: some View {
		TimelineView(.everyMinute) { context in
			controls(for: isNow ? context.date : pickedDate)
		}
	}

	func controls(for date: Date) -> some View {
		GlassEffectContainer(spacing: .paddingMedium) {
			VStack(alignment: .leading, spacing: .paddingMedium) {
				HStack(spacing: .paddingMedium) {
					hereButton
					locationPickerButton
				}
				HStack(spacing: .paddingMedium) {
					nowButton
					datePickerButton(for: date)
					timePickerButton(for: date)
				}
			}
			.frame(maxWidth: .infinity, alignment: .leading)
		}
		.paddingLarge(.horizontal)
		.paddingMedium(.vertical)
	}

	var nowButton: some View {
		Button {
			isNow = true
		} label: {
			Label("Now", systemImage: "arrow.down")
		}
		.buttonStyle(.control(selected: isNow))
	}

	var hereButton: some View {
		Button(action: useCurrentLocation) {
			Label("Here", systemImage: "location.fill")
		}
		.buttonStyle(.control(selected: isHere))
	}

	var locationPickerButton: some View {
		Button(action: selectLocation) {
			Label(isHere ? "Select Location" : "Selected Location", systemImage: "mappin")
		}
		.buttonStyle(.control(selected: !isHere))
	}

	func datePickerButton(for date: Date) -> some View {
		Button {
			pickedDate = date
			showDatePicker = true
		} label: {
			Label(date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
		}
		.buttonStyle(.control())
		.popover(isPresented: $showDatePicker) {
			DatePicker("Date", selection: pickedDateBinding, displayedComponents: [.date])
				.datePickerStyle(.graphical)
				.labelsHidden()
				.frame(width: 320)
				.padding()
				.presentationCompactAdaptation(.popover)
		}
	}

	func timePickerButton(for date: Date) -> some View {
		Button {
			pickedDate = date
			showTimePicker = true
		} label: {
			Label(date.formatted(date: .omitted, time: .shortened), systemImage: "clock")
		}
		.buttonStyle(.control())
		.popover(isPresented: $showTimePicker) {
			DatePicker("Time", selection: pickedDateBinding, displayedComponents: [.hourAndMinute])
				// No wheel on macOS; the default stepper field is the native fit there.
				#if os(iOS)
				.datePickerStyle(.wheel)
				#endif
				.labelsHidden()
				.frame(width: 240)
				.padding()
				.presentationCompactAdaptation(.popover)
		}
	}

	private func useCurrentLocation() {
		isHere = true
		requestLocation()
	}
}

#Preview {
	ShadeControlsView(selectLocation: {})
}
