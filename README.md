# Tool Metadata Linter

Audit your scripts directory for documentation quality. Detects missing descriptions, orphan scripts, and dead references in docs.

## Quick Start

```bash
# Audit all .sh and .py scripts in a directory
./tool-metadata-linter.sh

# Output JSON for CI/CD integration
./tool-metadata-linter.sh --json

# Auto-fix: add placeholder descriptions
./tool-metadata-linter.sh --fix
```

## What It Checks

- **PROPRE**: Script has a useful description (docstring or comment header)
- **PAUVRE**: Missing or empty description
- **ORPHELIN**: Script exists but isn't referenced in any documentation
- **DEAD-REF**: Documentation references a script that doesn't exist

## Exit Codes

- `0`: All scripts pass
- `1`: Issues found (useful for CI/CD gates)

## Requirements

- Bash 4+
- Standard Unix tools (grep, sed, sort)

## License

MIT
