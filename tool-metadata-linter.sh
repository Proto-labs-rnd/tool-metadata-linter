#!/usr/bin/env bash
# Tool Metadata Linter — Checks all scripts in tools/ for proper documentation
# Usage: ./tool-metadata-linter.sh [--fix] [--json]
#   --fix  : Add placeholder descriptions to scripts missing them
#   --json : Output JSON report

set -euo pipefail
TOOLS_DIR="$(cd "$(dirname "$0")" && pwd)"
REPORT=""
FIX_MODE=false
JSON_MODE=false

for arg in "$@"; do
  case "$arg" in
    --fix)   FIX_MODE=true ;;
    --json)  JSON_MODE=true ;;
  esac
done

clean=0
poor=0
orphan=0
poor_list=""
orphan_list=""

# Get all scripts referenced in TOOLS.md and EXPERIMENTS.md
referenced_scripts=$(grep -oP '[\w.-]+\.(sh|py)' "$TOOLS_DIR/../TOOLS.md" "$TOOLS_DIR/../EXPERIMENTS.md" 2>/dev/null | sort -u || true)

for f in "$TOOLS_DIR"/*.sh "$TOOLS_DIR"/*.py; do
  [ -f "$f" ] || continue
  fname=$(basename "$f")
  ext="${fname##*.}"

  # Check if referenced in docs
  is_referenced=false
  if echo "$referenced_scripts" | grep -q "$fname"; then
    is_referenced=true
  fi

  # Extract first meaningful line (skip shebang, blank lines)
  first_meaningful=""
  while IFS= read -r line; do
    [[ "$line" =~ ^#! ]] && continue
    [[ -z "$line" ]] && continue
    [[ "$line" =~ ^[[:space:]]*$ ]] && continue
    first_meaningful="$line"
    break
  done < "$f"

  # Evaluate description quality
  has_good_desc=false
  if [ -n "$first_meaningful" ]; then
    # Good: starts with # comment or """ with actual text
    if [[ "$first_meaningful" =~ ^#[^!] ]] && [ ${#first_meaningful} -gt 5 ]; then
      has_good_desc=true
    elif [[ "$first_meaningful" =~ ^\"\"\"[^\"] ]] && [ ${#first_meaningful} -gt 6 ]; then
      has_good_desc=true
    fi
  fi

  if $has_good_desc; then
    clean=$((clean + 1))
  else
    poor=$((poor + 1))
    poor_list="$poor_list\n  POOR: $fname — missing/empty description"

    if $FIX_MODE; then
      if [ "$ext" = "py" ]; then
        # Add docstring after shebang/encoding
        sed -i '1,/^$/s/^$/\n"""'"$fname"' — Auto-generated placeholder description. TODO: Update."""\n/' "$f" 2>/dev/null || true
      elif [ "$ext" = "sh" ]; then
        sed -i '1a\# '"$fname"' — Auto-generated placeholder description. TODO: Update.' "$f" 2>/dev/null || true
      fi
    fi
  fi

  if ! $is_referenced; then
    orphan=$((orphan + 1))
    orphan_list="$orphan_list\n  ORPHAN: $fname — not referenced in TOOLS.md or EXPERIMENTS.md"
  fi
done

# Check for referenced scripts that don't exist
dead_refs=""
for ref in $referenced_scripts; do
  [ -f "$TOOLS_DIR/$ref" ] || {
    orphan=$((orphan + 1))
    dead_refs="$dead_refs\n  DEAD-REF: $ref — referenced in docs but doesn't exist"
  }
done

# Output
if $JSON_MODE; then
  cat <<EOF
{"clean": $clean, "poor": $poor, "orphan": $orphan, "fix_applied": $FIX_MODE}
EOF
else
  echo "=== Tool Metadata Linter Report ==="
  echo "PROPRE: $clean | PAUVRE: $poor | ORPHELIN: $orphan"
  echo ""
  [ -n "$poor_list" ] && echo -e "Scripts pauvres:$poor_list" | head -20
  [ -n "$orphan_list" ] && echo -e "Scripts orphelins:$orphan_list" | head -20
  [ -n "$dead_refs" ] && echo -e "Références mortes:$dead_refs"
  $FIX_MODE && echo "" && echo "⚠️  Placeholders added — review and update descriptions"
fi

# Exit code: 0 if all clean, 1 if issues found
[ "$poor" -eq 0 ] && [ "$orphan" -eq 0 ] && exit 0 || exit 1
