public struct WeatherFetchToggle: Sendable {
	private let action: @MainActor @Sendable () -> Void

	init(_ action: @escaping @MainActor @Sendable () -> Void = {}) {
		self.action = action
	}

	@MainActor
	public func callAsFunction() {
		action()
	}
}
