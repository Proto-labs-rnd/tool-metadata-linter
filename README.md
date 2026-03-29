# Tool Metadata Linter 🔍

Audit your scripts directory for documentation quality. Detects missing descriptions, orphan scripts, and dead references — so your tools don't become a black box.

## Why?

Over time, scripts accumulate in `tools/` directories. Most get created during experiments and never documented. This linter answers: **"Which scripts are usable and which are mystery code?"**

On our own codebase: 85 scripts scanned → 42 documented (49%), 43 with no description, 21 dead references in docs.

## Quick Start

```bash
# Download
curl -O https://raw.githubusercontent.com/Proto-labs-rnd/tool-metadata-linter/master/tool-metadata-linter.sh
chmod +x tool-metadata-linter.sh

# Audit all .sh and .py scripts in a directory
cd your/tools/directory
/path/to/tool-metadata-linter.sh

# Output JSON for CI/CD
./tool-metadata-linter.sh --json

# Auto-fix: add TODO placeholders to undocumented scripts
./tool-metadata-linter.sh --fix
```

## What It Checks

| Category | Meaning |
|----------|---------|
| **PROPRE** ✅ | Script has a useful description (docstring or `# comment` header) |
| **PAUVRE** ⚠️ | Missing or empty description (bare `"""` or starts with `import`) |
| **ORPHELIN** 📂 | Script exists but isn't referenced in any `.md` file in parent dirs |
| **DEAD-REF** 💀 | Documentation references a script that doesn't exist |

## Example Output

```
=== Tool Metadata Linter Report ===
PROPRE: 42 | PAUVRE: 43 | ORPHELIN: 95

Scripts pauvres:
  POOR: bench_ollama.sh — missing/empty description
  POOR: browser-automation.py — missing/empty description
  ...

Références mortes:
  DEAD-REF: old-script.sh — referenced in docs but doesn't exist
```

## What Counts as a "Good" Description

**Python** — A docstring with actual text:
```python
#!/usr/bin/env python3
"""Browser automation tool — handles login, navigation, and screenshots."""
```

**Bash** — A comment header after the shebang:
```bash
#!/usr/bin/env bash
# Monitor Ollama models — check health, memory usage, and response times.
```

❌ **Not good enough**: empty `"""`, bare `import` statements, or no header at all.

## Exit Codes

- `0`: All scripts pass — clean bill of health
- `1`: Issues found — use as CI/CD gate

## Requirements

- Bash 4+
- Standard Unix tools (`grep`, `sed`, `sort`)

## Contributing

Found a bug or want to add a check? PRs welcome.

## License

MIT
