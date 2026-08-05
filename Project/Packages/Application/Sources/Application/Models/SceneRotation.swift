import SwiftUI

struct SceneRotation: Equatable {
	var userRotation: Angle
	var heading: Angle?

	var isTracking: Bool { heading != nil }

	var sceneAngle: Angle {
		-(heading ?? .zero)
	}

	var postAngle: Angle {
		userRotation
	}
}
