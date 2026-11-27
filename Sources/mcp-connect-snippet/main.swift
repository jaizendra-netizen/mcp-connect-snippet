import Foundation
import McpConnect

let usage = """
mcp-connect-snippet: turn a list of MCP servers into copy-paste connect snippets.

Follows the page https://www.onegtmlab.dev/tool-directory/mcp-servers (read 25 Oct 2026):
each server has a URL, a sign-in (API key, OAuth or Check docs) and a tool count.

  mcp-connect-snippet summary <catalogue.csv>
  mcp-connect-snippet find <term> <catalogue.csv>
  mcp-connect-snippet connect <name> <catalogue.csv>

Catalogue rows: name,category,url,signin,tools   (no commas or quotes inside a field)
"""

func fail(_ m: String) -> Never {
    FileHandle.standardError.write(Data((m + "\n").utf8))
    exit(1)
}

func load(_ path: String) -> [Server] {
    guard let text = try? String(contentsOfFile: path, encoding: .utf8) else { fail("cannot read \(path)") }
    do { return try Catalogue.parse(text) } catch CatalogueError.badRow(let line, let reason) { fail("line \(line): \(reason)") } catch { fail("\(error)") }
}

let args = Array(CommandLine.arguments.dropFirst())
switch args.first {
case "summary" where args.count == 2:
    let s = Catalogue.summary(load(args[1]))
    print("\(s.servers) servers, \(s.categories) categories, \(s.oauth) sign in with OAuth, \(s.apiKey) with an API key, \(s.checkDocs) to check in the docs, \(s.totalTools) tools in all")
case "find" where args.count == 3:
    let hits = Catalogue.find(load(args[2]), term: args[1])
    if hits.isEmpty { fail("no server matches \(args[1])") }
    for h in hits { print("\(h.name) | \(h.category) | \(h.signIn.rawValue) | \(h.tools) tools") }
case "connect" where args.count == 3:
    let hits = load(args[2]).filter { $0.name.lowercased() == args[1].lowercased() || $0.slug == args[1].lowercased() }
    guard let s = hits.first else { fail("no server named \(args[1])") }
    print(Snippet.render(for: s))
default:
    print(usage)
    exit(args.isEmpty ? 0 : 1)
}
