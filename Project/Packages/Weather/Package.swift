// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
	name: "Weather",
	platforms: [.iOS(.v26), .macOS(.v26)],
	products: [
		.library(
			name: "Weather",
			targets: ["Weather"],
		),
	],
	targets: [
		.target(
			name: "Weather",
			dependencies: [],
		),
		.testTarget(
			name: "WeatherTests",
			dependencies: ["Weather"],
		),
	],
)
