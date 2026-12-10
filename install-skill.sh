#!/usr/bin/env bash
# Interactively symlink skills and agents from this dotfiles repo into
# ~/.claude/ (personal) or <project>/.claude/ (project-level).

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$DOTFILES/.claude/skills"
AGENTS_SRC="$DOTFILES/.claude/agents"

die()  { echo "error: $*" >&2; exit 1; }
info() { echo "  $*"; }

link_skill() {
  local src=$1 target=$2
  local f fname ftarget answer

  mkdir -p "$target"

  for f in "$src"/*; do
    fname="$(basename "$f")"
    ftarget="$target/$fname"

    if [ -L "$ftarget" ] && [ "$(readlink "$ftarget")" = "$f" ]; then
      info "ok     $fname"
    elif [ -L "$ftarget" ] || [ -e "$ftarget" ]; then
      echo
      echo "  '$fname' already exists in $(basename "$target")."
      read -rp "  Replace or skip? (r/s): " answer
      case "$answer" in
        r|R) rm -f "$ftarget"; ln -s "$f" "$ftarget"; info "linked $fname" ;;
        *)   info "skip   $fname" ;;
      esac
    else
      ln -s "$f" "$ftarget"
      info "linked $fname"
    fi
  done
}

link_agent() {
  local src=$1 target_dir=$2
  local fname ftarget answer

  mkdir -p "$target_dir"
  fname="$(basename "$src")"
  ftarget="$target_dir/$fname"

  if [ -L "$ftarget" ] && [ "$(readlink "$ftarget")" = "$src" ]; then
    info "ok     $fname"
  elif [ -L "$ftarget" ] || [ -e "$ftarget" ]; then
    echo
    echo "  '$fname' already exists in $(basename "$target_dir")."
    read -rp "  Replace or skip? (r/s): " answer
    case "$answer" in
      r|R) rm -f "$ftarget"; ln -s "$src" "$ftarget"; info "linked $fname" ;;
      *)   info "skip   $fname" ;;
    esac
  else
    ln -s "$src" "$ftarget"
    info "linked $fname"
  fi
}

pick_items() {
  local items_ref=$1 prompt=$2 output_ref=$3
  local token answer
  local -a _items _selected

  eval "_items=(\"\${${items_ref}[@]}\")"

  read -rp "$prompt (e.g. 1 3 4, 'all', or 'none'): " answer

  _selected=()
  if [ "$answer" = "all" ]; then
    _selected=("${_items[@]}")
  elif [ "$answer" != "none" ]; then
    read -ra tokens <<< "$answer"
    for token in "${tokens[@]}"; do
      [[ "$token" =~ ^[0-9]+$ ]] && (( token >= 1 && token <= ${#_items[@]} )) \
        || die "invalid choice: $token"
      _selected+=("${_items[$((token-1))]}")
    done
  fi

  eval "${output_ref}=(\"\${_selected[@]}\")"
}

# ── pick skills ──────────────────────────────────────────────────────────────

skills=()
while IFS= read -r s; do skills+=("$s"); done < <(find "$SKILLS_SRC" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort)

[ "${#skills[@]}" -gt 0 ] || die "no skills found in $SKILLS_SRC"

echo
echo "Available skills:"
for i in "${!skills[@]}"; do
  printf "  %d) %s\n" "$((i+1))" "${skills[$i]}"
done
echo

selected_skills=()
pick_items skills "Pick skills" selected_skills

# ── pick agents ──────────────────────────────────────────────────────────────

agents=()
while IFS= read -r a; do agents+=("$a"); done < <(find "$AGENTS_SRC" -mindepth 1 -maxdepth 1 -name "*.md" -exec basename {} \; 2>/dev/null | sort)

selected_agents=()
if [ "${#agents[@]}" -gt 0 ]; then
  echo
  echo "Available agents:"
  for i in "${!agents[@]}"; do
    printf "  %d) %s\n" "$((i+1))" "${agents[$i]}"
  done
  echo

  pick_items agents "Pick agents" selected_agents
fi

[ "${#selected_skills[@]}" -gt 0 ] || [ "${#selected_agents[@]}" -gt 0 ] || die "nothing selected"

# ── pick scope ───────────────────────────────────────────────────────────────

echo
echo "Install as:"
echo "  1) Personal  (~/.claude/)"
echo "  2) Project   (<project>/.claude/)"
echo

read -rp "Scope (1/2): " scope

case "$scope" in
  1)
    for skill in "${selected_skills[@]}"; do
      echo
      echo "Skill: $skill"
      link_skill "$SKILLS_SRC/$skill" "$HOME/.claude/skills/$skill"
    done
    for agent in "${selected_agents[@]}"; do
      echo
      echo "Agent: $agent"
      link_agent "$AGENTS_SRC/$agent" "$HOME/.claude/agents"
    done
    ;;
  2)
    read -rp "Project directory: " project_dir
    project_dir="${project_dir/#\~/$HOME}"
    [ -d "$project_dir" ] || die "directory not found: $project_dir"
    for skill in "${selected_skills[@]}"; do
      echo
      echo "Skill: $skill"
      link_skill "$SKILLS_SRC/$skill" "$project_dir/.claude/skills/$skill"
    done
    for agent in "${selected_agents[@]}"; do
      echo
      echo "Agent: $agent"
      link_agent "$AGENTS_SRC/$agent" "$project_dir/.claude/agents"
    done
    ;;
  *)
    die "invalid scope: $scope"
    ;;
esac

echo
echo "Done."
