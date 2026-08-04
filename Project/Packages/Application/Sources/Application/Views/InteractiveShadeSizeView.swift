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

	@AppStorage(UserDefaults.Key.RotationDegrees) private var storedRotationDegrees = 0.0

	@State private var rotation: Angle
	@State private var rotationAtDragStart: Angle

	init(solarPosition: SolarPosition, cloudCover: Double) {
		self.solarPosition = solarPosition
		self.cloudCover = cloudCover

		let stored = UserDefaults.standard.double(forKey: UserDefaults.Key.RotationDegrees)
		let restored = Angle.degrees(stored.wrappedToHalfTurn)

		_rotation = State(initialValue: restored)
		_rotationAtDragStart = State(initialValue: restored)
	}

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
			rotation: rotation,
			sunElevation: solarPosition.elevation,
			cloudCover: cloudCover
		)
		.animation(.easeInOut(duration: Self.positionAnimationDuration), value: solarPosition)
		.animation(.easeInOut(duration: Self.weatherAnimationDuration), value: cloudCover)
	}

	var rotationDrag: some Gesture {
		DragGesture(minimumDistance: 0)
			.onChanged { value in
				rotation = rotationAtDragStart + .degrees(value.translation.width * Self.degreesPerPoint)
			}
			.onEnded { _ in
				rotationAtDragStart = rotation
				storedRotationDegrees = rotation.degrees
			}
	}

	private func resetRotation() {
		let upright = Angle.degrees(rotation.degrees.nearestQuarterTurn)

		withAnimation(.easeInOut(duration: Self.resetAnimationDuration)) {
			rotation = upright
		}
		rotationAtDragStart = upright
		storedRotationDegrees = upright.degrees
	}
}

#Preview("Sun high") {
	InteractiveShadeSizeView(
		solarPosition: SolarPosition(elevation: 40, azimuth: 150),
		cloudCover: 0
	)
}

#Preview("Overcast") {
	InteractiveShadeSizeView(
		solarPosition: SolarPosition(elevation: 40, azimuth: 150),
		cloudCover: 1
	)
}
