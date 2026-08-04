import SwiftUI

/// The two turns the shade view is under: the device's, which carries the whole
/// scene, and the user's, which turns the post alone.
struct SceneRotation: Equatable {
	/// The turn the user has dialled in by dragging.
	var userRotation: Angle
	/// The device's facing, or `nil` when the compass isn't tracking.
	var heading: Angle?

	var isTracking: Bool { heading != nil }

	/// The scene's own turn, followed by the shadow and the north indicator as well
	/// as the post. Facing east puts north on the viewer's left, so the scene turns
	/// against the heading.
	var sceneAngle: Angle {
		-(heading ?? .zero)
	}

	/// The post's turn within the scene. The shadow keeps its bearing, so this
	/// reads as spinning the post in place.
	var postAngle: Angle {
		userRotation
	}
}
