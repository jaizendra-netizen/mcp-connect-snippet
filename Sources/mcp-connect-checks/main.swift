import Foundation
import McpConnect

var failures = 0
var count = 0
func check(_ name: String, _ ok: Bool) {
    count += 1
    if !ok { failures += 1; print("FAIL \(name)") }
}

// Made-up servers on example.test, not real vendors. Figures are illustrative.
let sample = """
name,category,url,signin,tools
# made-up servers on example.test
Example Leads,Sourcing,https://mcp.example.test/v1/mcp?token={YOUR-API-KEY},API key,2
Example Chat,LinkedIn outreach,https://mcp.example.test/chat,OAuth,56
Example Scraper,Research and scraping,https://mcp.example.test/scrape,Check docs,29
Example CRM,CRM,https://mcp.example.test/crm/mcp,OAuth,48
"""

let servers = try! Catalogue.parse(sample)
check("parses 4 rows, skipping header and comment", servers.count == 4)
check("sign-in label parsed", servers[1].signIn == .oauth && servers[0].signIn == .apiKey && servers[2].signIn == .checkDocs)
check("tool count parsed", servers[1].tools == 56)

let sum = Catalogue.summary(servers)
check("summary counts", sum == Summary(servers: 4, oauth: 2, apiKey: 1, checkDocs: 1, categories: 4, totalTools: 135))

func fails(_ text: String) -> Bool { (try? Catalogue.parse(text)) == nil }
check("rejects 4 fields", fails("a,b,https://x.test,OAuth"))
check("rejects unknown sign-in", fails("a,b,https://x.test,Magic,3"))
check("rejects http url", fails("a,b,http://x.test,OAuth,3"))
check("rejects non-numeric tools", fails("a,b,https://x.test,OAuth,many"))

let leads = servers[0]
check("placeholder detected", leads.hasKeyPlaceholder)
check("env name", leads.keyEnvName == "EXAMPLE_LEADS_API_KEY")
check("slug", leads.slug == "example-leads")
check("url uses env var", Snippet.url(for: leads) == "https://mcp.example.test/v1/mcp?token=${EXAMPLE_LEADS_API_KEY}")
check("claude command quotes the key url",
      Snippet.claudeCommand(for: leads) == "claude mcp add --transport http example-leads \"https://mcp.example.test/v1/mcp?token=$EXAMPLE_LEADS_API_KEY\"")
check("plain url command",
      Snippet.claudeCommand(for: servers[1]) == "claude mcp add --transport http example-chat https://mcp.example.test/chat")

let json = Snippet.mcpJson(for: servers[3])
check("mcp.json is valid JSON", (try? JSONSerialization.jsonObject(with: Data(json.utf8))) != nil)
check("mcp.json shape", json.contains("\"mcpServers\"") && json.contains("\"example-crm\"") && json.contains("\"type\": \"http\""))

check("oauth next step mentions /mcp", Snippet.nextStep(for: servers[1]).contains("/mcp"))
check("api key next step names the variable", Snippet.nextStep(for: leads).contains("EXAMPLE_LEADS_API_KEY"))
check("check-docs next step says docs", Snippet.nextStep(for: servers[2]).contains("docs"))

check("find by name", Catalogue.find(servers, term: "chat").count == 1)
check("find by category is case-insensitive", Catalogue.find(servers, term: "CRM").count == 1)
check("find none", Catalogue.find(servers, term: "zzz").isEmpty)

print(failures == 0 ? "ok: \(count) checks passed" : "\(failures) of \(count) checks failed")
exit(failures == 0 ? 0 : 1)
