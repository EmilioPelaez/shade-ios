import SwiftUI
import Models
import ShadeViews

struct InteractiveShadeSizeView: View {
	static let degreesPerPoint = 0.5
	static let positionAnimationDuration: TimeInterval = 0.3
	static let weatherAnimationDuration: TimeInterval = 1.5
	static let resetAnimationDuration: TimeInterval = 0.3

	let solarPosition: SolarPosition
	let cloudCover: Double
	let heading: Angle?

	@Binding var userRotation: Angle

	var rotation: SceneRotation {
		SceneRotation(userRotation: userRotation, heading: heading)
	}

	@AppStorage(UserDefaults.Key.RotationDegrees) private var storedRotationDegrees = 0.0

	@State private var rotationAtDragStart: Angle?

	var body: some View {
		VStack(spacing: 0) {
			Spacer()
			shadeSizeView
			Spacer()
		}
		.contentShape(Rectangle())
		.onTapGesture(count: 2, perform: resetRotation)
		.simultaneousGesture(rotationDrag)
	}

	var shadeSizeView: some View {
		ShadeSizeView(
			shadeSize: .calculate(from: solarPosition),
			rotation: rotation.sceneAngle,
			postRotation: rotation.postAngle,
			sunElevation: solarPosition.elevation,
			cloudCover: cloudCover
		)
		.animation(.easeInOut(duration: Self.positionAnimationDuration), value: solarPosition)
		.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)
	}

	var rotationDrag: some Gesture {
		DragGesture(minimumDistance: 0)
			.onChanged { value in
				let start = rotationAtDragStart ?? userRotation
				rotationAtDragStart = start
				userRotation = start + .degrees(value.translation.width * Self.degreesPerPoint)
			}
			.onEnded { _ in
				rotationAtDragStart = nil
				storedRotationDegrees = userRotation.degrees
			}
	}

	private func resetRotation() {
		let upright = userRotation.nearestQuarterTurn

		withAnimation(.easeInOut(duration: Self.resetAnimationDuration)) {
			userRotation = upright
		}
		rotationAtDragStart = nil
		storedRotationDegrees = upright.degrees
	}
}

#Preview("Sun high") {
	@Previewable @State var userRotation = Angle.zero

	InteractiveShadeSizeView(
		solarPosition: SolarPosition(elevation: 40, azimuth: 150),
		cloudCover: 0,
		heading: nil,
		userRotation: $userRotation
	)
}

#Preview("Overcast") {
	@Previewable @State var userRotation = Angle.zero

	InteractiveShadeSizeView(
		solarPosition: SolarPosition(elevation: 40, azimuth: 150),
		cloudCover: 1,
		heading: nil,
		userRotation: $userRotation
	)
}

#Preview("Facing east") {
	@Previewable @State var userRotation = Angle.zero

	InteractiveShadeSizeView(
		solarPosition: SolarPosition(elevation: 40, azimuth: 150),
		cloudCover: 0,
		heading: .degrees(90),
		userRotation: $userRotation
	)
}
