import Foundation

/// The Apple Weather marks and legal link, which any view showing WeatherKit
/// data is required to display.
///
/// The URLs are served rather than fixed, so they are always read from
/// `WeatherService.attribution` and never hardcoded.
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
