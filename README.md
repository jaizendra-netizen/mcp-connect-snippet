# mcp-connect-snippet

A small Swift command-line tool for the job behind the page
[Official MCP servers for GTM tools](https://www.onegtmlab.dev/tool-directory/mcp-servers): you have the URL, the sign-in
type and the tool count of an MCP server, and you want the exact snippet to connect it to Claude Code.

It follows the structure of that page, **read 25 Oct 2026**: every server has a URL to paste, a sign-in shown as
API key, OAuth or Check docs, and a number of tools. Some API-key servers show a placeholder such as `{YOUR-API-KEY}` inside
the URL. Servers change, so check the vendor's own docs before relying on a snippet. Swift 5.9 or later, no dependencies.

## What it does

You keep a small catalogue file (`name,category,url,signin,tools`, one server per line). The tool then:

- `summary` prints the same header figures the page shows: how many servers, how many categories, how many sign in with
  OAuth, with an API key, or need a docs check.
- `find` looks a server up by name or category.
- `connect` prints a `claude mcp add --transport http` command and a `.mcp.json` block. A `{YOUR-API-KEY}` placeholder is
  turned into an environment variable reference so the key is not typed into a file, and the last line says what is left to
  do for that sign-in type (OAuth: run `/mcp`; API key: export the variable and keep the file out of version control).

```bash
swift run mcp-connect-snippet summary examples/catalogue.csv
swift run mcp-connect-snippet find crm examples/catalogue.csv
swift run mcp-connect-snippet connect "Example Leads" examples/catalogue.csv
```

`examples/catalogue.csv` is made up: the servers are on `example.test`, not real vendors. For real servers copy the row from
the directory page.

## Test

```bash
swift run mcp-connect-checks
```

The checks run the parser, the summary counts, the placeholder handling, the generated command and `.mcp.json` (parsed as
JSON) and the next-step text per sign-in type, all on the made-up catalogue. MIT licensed.
