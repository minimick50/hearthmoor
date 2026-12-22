#!/bin/bash
# parse check of the dev copy: import and list script errors
cd ${1:-/tmp/claude-0/s/547750575692/scratchpad/dev}; timeout 170 godot --headless --path . --import > /tmp/claude-0/s/547750575692/scratchpad/imp_dev.log 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR" -A1 /tmp/claude-0/s/547750575692/scratchpad/imp_dev.log | grep -v "^--" | paste - - | sed 's/SCRIPT ERROR: //;s/ at: GDScript::reload//' | grep -v "because of a parser error\|doesn't have a set type\|Failed to load script\|Failed to create an autoload" | sort -u | head -${2:-30}
