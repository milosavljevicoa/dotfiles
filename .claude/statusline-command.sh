#!/bin/sh
# Claude Code status line: model | directory | git branch | context bar
# Line 2: rate limit usage (5-hour and 7-day) when available

input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "unknown"')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
dir=$(basename "$cwd")

# Git branch: empty string if not in a repo (no errors surfaced)
branch=$(git --git-dir="$cwd/.git" symbolic-ref --short HEAD 2>/dev/null)

# Context window totals
total_input=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
ctx_size=$(echo "$input" | jq -r '.context_window.context_window_size // 0')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Build progress bar (10 chars wide) using used_percentage
if [ -n "$used_pct" ]; then
  filled=$(echo "$used_pct" | awk '{v=int($1/10 + 0.5); if(v>10) v=10; print v}')
  empty=$((10 - filled))
  bar=""
  i=0; while [ $i -lt "$filled" ]; do bar="${bar}#"; i=$((i+1)); done
  i=0; while [ $i -lt "$empty" ];  do bar="${bar}-"; i=$((i+1)); done
  pct_label=$(echo "$used_pct" | awk '{printf "%.0f%%", $1}')
  ctx_part=" [${bar}] ${pct_label}"
else
  ctx_part=""
fi

# Directory + branch
if [ -n "$branch" ]; then
  dir_part="${dir} (${branch})"
else
  dir_part="${dir}"
fi

# Format total input tokens as compact string (e.g. 12345 -> 12.3kt)
if [ "$total_input" -gt 0 ] 2>/dev/null; then
  tok_fmt=$(echo "$total_input" | awk '{printf "%.1fkt", $1/1000}')
  tok_part="  ${tok_fmt}"
else
  tok_part=""
fi

# --- Line 1 ---
line1=$(printf "%s  %s%s%s" "$model" "$dir_part" "$tok_part" "$ctx_part")

# --- Line 2: rate limit usage (Claude.ai subscription only) ---
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

five_resets=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
week_resets=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

if [ -n "$five_pct" ] || [ -n "$week_pct" ]; then
  line2=""
  if [ -n "$five_pct" ]; then
    five_label="Current session: $(printf '%.0f%%' "$five_pct") used"
    if [ -n "$five_resets" ]; then
      five_reset_fmt=$(date -r "$five_resets" "+%H:%M" 2>/dev/null)
      [ -n "$five_reset_fmt" ] && five_label="${five_label} (resets at ${five_reset_fmt})"
    fi
    line2="$five_label"
  fi
  if [ -n "$week_pct" ]; then
    week_label="Current week: $(printf '%.0f%%' "$week_pct") used"
    if [ -n "$week_resets" ]; then
      week_reset_fmt=$(date -r "$week_resets" "+%a, %b %d at %H:%M" 2>/dev/null)
      [ -n "$week_reset_fmt" ] && week_label="${week_label} (resets on ${week_reset_fmt})"
    fi
    line2="${line2:+${line2}    }${week_label}"
  fi
  printf "%s\n%s" "$line1" "$line2"
else
  printf "%s" "$line1"
fi
