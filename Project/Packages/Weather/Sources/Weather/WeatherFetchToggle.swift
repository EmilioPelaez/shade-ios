/// Switches weather fetching on or off from below the provider. A struct that
/// calls as a function rather than a bare closure, so it reads as an action at
/// the call site and the environment carries a named type — the same shape
/// SwiftUI vends `DismissAction` and `OpenURLAction` in.
public struct WeatherFetchToggle: Sendable {
	private let action: @MainActor @Sendable () -> Void

	/// Defaults to doing nothing, which is what the environment needs when there
	/// is no provider above to switch.
	init(_ action: @escaping @MainActor @Sendable () -> Void = {}) {
		self.action = action
	}

	@MainActor
	public func callAsFunction() {
		action()
	}
}
