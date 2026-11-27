#!/bin/sh
# Runs the CLI on the made-up catalogue in examples/catalogue.csv.
set -e
swift run mcp-connect-snippet summary examples/catalogue.csv
swift run mcp-connect-snippet find crm examples/catalogue.csv
swift run mcp-connect-snippet connect "Example Leads" examples/catalogue.csv
swift run mcp-connect-snippet connect example-chat examples/catalogue.csv
