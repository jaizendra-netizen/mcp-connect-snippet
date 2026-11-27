import Foundation

public enum Snippet {
    /// The URL to paste: an API-key placeholder becomes a reference to an environment variable so the
    /// key is not typed into a config file.
    public static func url(for s: Server) -> String {
        s.url.replacingOccurrences(of: "{YOUR-API-KEY}", with: "${\(s.keyEnvName)}")
    }

    /// Shell form for Claude Code: `claude mcp add --transport http <slug> <url>`.
    public static func claudeCommand(for s: Server) -> String {
        let u = url(for: s)
        let quoted = s.hasKeyPlaceholder ? "\"\(u.replacingOccurrences(of: "${", with: "$").replacingOccurrences(of: "}", with: ""))\"" : u
        return "claude mcp add --transport http \(s.slug) \(quoted)"
    }

    /// Project file form (.mcp.json), which expands ${VAR} in the url.
    public static func mcpJson(for s: Server) -> String {
        """
        {
          "mcpServers": {
            "\(s.slug)": {
              "type": "http",
              "url": "\(url(for: s))"
            }
          }
        }
        """
    }

    /// What the reader still has to do, taken from the sign-in label.
    public static func nextStep(for s: Server) -> String {
        switch s.signIn {
        case .oauth: return "Sign-in is OAuth: after adding it, run /mcp inside Claude Code and follow the browser prompt."
        case .apiKey: return "Sign-in is an API key: export \(s.keyEnvName) before starting Claude Code; the key goes in the URL, so keep the file out of version control."
        case .checkDocs: return "The directory says to check the vendor's docs for how this server signs in; do that before relying on the snippet."
        }
    }

    public static func render(for s: Server) -> String {
        [
            "# \(s.name) (\(s.category), \(s.tools) tools, sign-in: \(s.signIn.rawValue))",
            "",
            claudeCommand(for: s),
            "",
            "# or in .mcp.json",
            mcpJson(for: s),
            "",
            nextStep(for: s),
        ].joined(separator: "\n")
    }
}
