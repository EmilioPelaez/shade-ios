import Foundation

public struct WeatherAttributionInfo: Sendable, Equatable {
	public let lightMarkURL: URL
	public let darkMarkURL: URL
	public let legalPageURL: URL

	public init(lightMarkURL: URL, darkMarkURL: URL, legalPageURL: URL) {
		self.lightMarkURL = lightMarkURL
		self.darkMarkURL = darkMarkURL
		self.legalPageURL = legalPageURL
	}
}
