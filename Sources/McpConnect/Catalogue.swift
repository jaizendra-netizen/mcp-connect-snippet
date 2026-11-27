import Foundation

/// How a server signs you in, using the three labels the page "Official MCP servers for GTM tools"
/// (read 25 Oct 2026) shows in its Sign-in column.
public enum SignIn: String {
    case apiKey = "API key"
    case oauth = "OAuth"
    case checkDocs = "Check docs"
}

public struct Server: Equatable {
    public let name: String
    public let category: String
    public let url: String
    public let signIn: SignIn
    public let tools: Int

    public init(name: String, category: String, url: String, signIn: SignIn, tools: Int) {
        self.name = name
        self.category = category
        self.url = url
        self.signIn = signIn
        self.tools = tools
    }

    /// The page shows API-key servers with a placeholder such as `{YOUR-API-KEY}` inside the URL.
    public var hasKeyPlaceholder: Bool { url.contains("{YOUR-API-KEY}") }

    /// Environment variable name for the key, e.g. "Example Leads" -> EXAMPLE_LEADS_API_KEY.
    public var keyEnvName: String {
        let up = name.uppercased().map { $0.isLetter || $0.isNumber ? $0 : "_" }
        return String(up) + "_API_KEY"
    }

    /// A short server id safe to use in `claude mcp add`: "Example Leads" -> example-leads.
    public var slug: String {
        let low = name.lowercased().map { $0.isLetter || $0.isNumber ? $0 : "-" }
        return String(low).split(separator: "-", omittingEmptySubsequences: true).joined(separator: "-")
    }
}

public enum CatalogueError: Error, Equatable {
    case badRow(line: Int, reason: String)
}

public struct Summary: Equatable {
    public let servers: Int
    public let oauth: Int
    public let apiKey: Int
    public let checkDocs: Int
    public let categories: Int
    public let totalTools: Int

    public init(servers: Int, oauth: Int, apiKey: Int, checkDocs: Int, categories: Int, totalTools: Int) {
        self.servers = servers
        self.oauth = oauth
        self.apiKey = apiKey
        self.checkDocs = checkDocs
        self.categories = categories
        self.totalTools = totalTools
    }
}

public enum Catalogue {
    /// Parses `name,category,url,signin,tools` rows. Fields contain no commas and no quotes.
    /// Lines starting with `#` and blank lines are skipped; a first row beginning `name,` is the header.
    public static func parse(_ text: String) throws -> [Server] {
        var out: [Server] = []
        for (i, raw) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") || line.lowercased().hasPrefix("name,") { continue }
            let f = line.split(separator: ",", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
            guard f.count == 5 else { throw CatalogueError.badRow(line: i + 1, reason: "expected 5 fields, got \(f.count)") }
            guard let signIn = SignIn(rawValue: f[3]) else {
                throw CatalogueError.badRow(line: i + 1, reason: "sign-in must be API key, OAuth or Check docs, got \(f[3])")
            }
            guard let tools = Int(f[4]), tools >= 0 else { throw CatalogueError.badRow(line: i + 1, reason: "tools must be a whole number") }
            guard f[2].hasPrefix("https://") else { throw CatalogueError.badRow(line: i + 1, reason: "url must start with https://") }
            out.append(Server(name: f[0], category: f[1], url: f[2], signIn: signIn, tools: tools))
        }
        return out
    }

    public static func summary(_ servers: [Server]) -> Summary {
        Summary(
            servers: servers.count,
            oauth: servers.filter { $0.signIn == .oauth }.count,
            apiKey: servers.filter { $0.signIn == .apiKey }.count,
            checkDocs: servers.filter { $0.signIn == .checkDocs }.count,
            categories: Set(servers.map { $0.category }).count,
            totalTools: servers.reduce(0) { $0 + $1.tools }
        )
    }

    public static func find(_ servers: [Server], term: String) -> [Server] {
        let t = term.lowercased()
        return servers.filter { $0.name.lowercased().contains(t) || $0.category.lowercased().contains(t) }
    }
}
