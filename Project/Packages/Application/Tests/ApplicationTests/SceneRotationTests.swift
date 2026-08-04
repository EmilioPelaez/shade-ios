import Testing
import SwiftUI
@testable import Application

struct SceneRotationTests {
	/// Wrapping subtracts whole turns, so results land a hair off the round number.
	static func expect(_ angle: Angle, isCloseTo expected: Angle, _ comment: Comment? = nil) {
		#expect(abs((angle - expected).degrees) < 0.000_001, comment)
	}

	// MARK: Aggregation

	@Test
	func withoutACompassTheSceneStaysPut() {
		let rotation = SceneRotation(userRotation: .degrees(30), heading: nil)

		#expect(rotation.sceneAngle == .zero)
		#expect(rotation.postAngle == .degrees(30))
		#expect(!rotation.isTracking)
	}

	@Test
	func facingEastTurnsTheSceneQuarterTurnAnticlockwise() {
		let rotation = SceneRotation(userRotation: .zero, heading: .degrees(90))

		#expect(rotation.sceneAngle == .degrees(-90))
		#expect(rotation.isTracking)
	}

	/// The two turns are independent: the device carries the whole scene, the drag
	/// only spins the post.
	@Test
	func theUserRotationDoesNotMoveTheScene() {
		let rotation = SceneRotation(userRotation: .degrees(45), heading: .degrees(90))

		#expect(rotation.sceneAngle == .degrees(-90))
		#expect(rotation.postAngle == .degrees(45))
	}

	@Test
	func aZeroHeadingStillCountsAsTracking() {
		#expect(SceneRotation(userRotation: .zero, heading: .zero).isTracking)
	}

	// MARK: Continuous readings

	@Test
	func crossingNorthTurnsTheShortWay() {
		Self.expect(Angle.degrees(359).continuing(from: .degrees(358)), isCloseTo: .degrees(359))
		Self.expect(Angle.degrees(1).continuing(from: .degrees(359)), isCloseTo: .degrees(361))
		Self.expect(Angle.degrees(359).continuing(from: .degrees(361)), isCloseTo: .degrees(359))
	}

	@Test
	func aSteadyReadingDoesNotDrift() {
		Self.expect(Angle.degrees(120).continuing(from: .degrees(120)), isCloseTo: .degrees(120))
	}

	@Test
	func everyStepStaysWithinAHalfTurn() {
		let readings = stride(from: 0.0, to: 1080.0, by: 7)
			.map { Angle.degrees($0.truncatingRemainder(dividingBy: 360)) }

		let unwrapped = readings.dropFirst().reduce(into: [readings[0]]) { result, reading in
			result.append(reading.continuing(from: result[result.count - 1]))
		}

		#expect(zip(unwrapped, unwrapped.dropFirst()).allSatisfy { abs(($1 - $0).degrees) <= 180.000_001 })
	}

	// MARK: Folding

	@Test(arguments: [(0.0, 0.0), (180.0, 180.0), (181.0, -179.0), (-180.0, 180.0), (360.0, 0.0), (450.0, 90.0)])
	func wrappingFoldsToAHalfTurn(input: Double, expected: Double) {
		Self.expect(Angle.degrees(input).wrappedToHalfTurn, isCloseTo: .degrees(expected))
	}

	@Test(arguments: [(0.0, 0.0), (44.0, 0.0), (46.0, 90.0), (100.0, 90.0), (-100.0, -90.0), (179.0, 180.0)])
	func snappingRoundsToAQuarterTurn(input: Double, expected: Double) {
		Self.expect(Angle.degrees(input).nearestQuarterTurn, isCloseTo: .degrees(expected))
	}
}
