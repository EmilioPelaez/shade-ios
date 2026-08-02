import Testing
import CoreGraphics
@testable import ShadeViews

struct ConvexHullTests {
	static let unitSquare = [
		CGPoint(x: 0, y: 0),
		CGPoint(x: 10, y: 0),
		CGPoint(x: 10, y: 10),
		CGPoint(x: 0, y: 10),
	]

	@Test
	func hullOfASquareIsItsFourCorners() {
		let hull = Self.unitSquare.convexHull

		#expect(hull.count == 4)
		#expect(Set(hull.map(\.debugKey)) == Set(Self.unitSquare.map(\.debugKey)))
	}

	@Test
	func interiorPointsAreExcluded() {
		let hull = (Self.unitSquare + [CGPoint(x: 5, y: 5), CGPoint(x: 3, y: 7)]).convexHull

		#expect(hull.count == 4)
		#expect(!hull.contains { $0 == CGPoint(x: 5, y: 5) })
	}

	@Test
	func everyHullPointComesFromTheInput() {
		let points = Self.unitSquare + [CGPoint(x: 20, y: 4), CGPoint(x: -5, y: 6)]
		let keys = Set(points.map(\.debugKey))

		for point in points.convexHull {
			#expect(keys.contains(point.debugKey))
		}
	}

	/// The post and its offset copy: a diagonal offset yields a six-sided silhouette.
	@Test
	func hullOfTwoOffsetSquaresIsSixSided() {
		let offset = Self.unitSquare.map { CGPoint(x: $0.x + 20, y: $0.y + 20) }

		#expect((Self.unitSquare + offset).convexHull.count == 6)
	}

	@Test(arguments: [0, 1, 2])
	func degenerateInputIsReturnedUnchanged(count: Int) {
		let points = Array(Self.unitSquare.prefix(count))

		#expect(points.convexHull.count == count)
	}

	/// Zero shadow offset means every point is duplicated; the hull must still be
	/// the square rather than crashing or collapsing.
	@Test
	func duplicatePointsCollapseToTheSquare() {
		#expect((Self.unitSquare + Self.unitSquare).convexHull.count == 4)
	}
}

private extension CGPoint {
	var debugKey: String { "\(x),\(y)" }
}
