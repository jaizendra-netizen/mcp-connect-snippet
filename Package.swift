// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "mcp-connect-snippet",
    targets: [
        .target(name: "McpConnect"),
        .executableTarget(name: "mcp-connect-snippet", dependencies: ["McpConnect"]),
        // Plain executable test runner: `swift run mcp-connect-checks` (no XCTest needed).
        .executableTarget(name: "mcp-connect-checks", dependencies: ["McpConnect"]),
    ]
)
