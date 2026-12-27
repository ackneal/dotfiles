# Shared by setup.sh and the selective Cloud installer.
rename_frontmatter() {
  local name=$1 src=$2
  awk -v name="$name" '
    NR == 1 && $0 == "---" { frontmatter = 1 }
    NR > 1 && $0 == "---" { frontmatter = 0 }
    frontmatter && $0 == "name: " name { $0 = "name: peer-" name; renamed++ }
    { print }
    END { if (renamed != 1) exit 1 }
  ' "$src"
}

render_skill() {
  # Qualify routing hints and labels that name their target, not ordinary prose.
  rename_frontmatter "$1" "$2" |
    sed -E '1,/^---$/ {
      /^description: /s/(Use|and) (address-review|code-review|implement-change|refine-task|write-artifact) (for|to) /\1 peer-\2 \3 /g
    }' |
    sed '
      s@\[\([a-z0-9][a-z0-9-]*\)\](\.\./\1/SKILL\.md)@[peer-\1](../\1/SKILL.md)@g
      s@](\.\./\([a-z0-9][a-z0-9-]*\)/\([^)]*\.md\))@](../peer-\1/\2)@g
    '
}

plan_install() {
  root=${project:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}}
  local config=$root name src out
  local roles=(developer verifier reviewer)
  if [[ -n $project ]]; then config=$project/.claude; fi

  # Refuse a layout switch rather than leaving two discoverable copies.
  local plugin=$config/skills/peer prefix other
  local incompatible=()
  if [[ $mode == local && -z $project ]]; then
    if [[ -e $plugin || -L $plugin ]]; then
      [[ -L $plugin && $(readlink "$plugin") == "$peer/claude" ]] || fail "Conflict: reconcile the Claude plugin at $plugin"
    fi
    [[ $peer/claude/skills -ef $peer/skills ]] || fail "Broken plugin skills: $peer/claude/skills"
    [[ -f $peer/claude/.claude-plugin/plugin.json ]] || fail 'Missing Claude plugin manifest'
    for name in "${roles[@]}"; do
      [[ -f $peer/claude/agents/$name.md ]] || fail "Missing Claude agent: $name"
      other=$config/agents/peer-$name.md
      [[ ! -e $other && ! -L $other ]] || fail "Conflict: reconcile the existing Claude layout at $other"
    done
    incompatible=(peer- "")
  else
    [[ ! -e $plugin && ! -L $plugin ]] || fail "Conflict: reconcile the Claude plugin at $plugin"
    if [[ $mode == local ]]; then incompatible=(peer-); else incompatible=(""); fi
  fi
  for prefix in "${incompatible[@]}"; do
    for name in "${skills[@]}"; do
      other=$config/skills/$prefix$name
      [[ ! -e $other && ! -L $other ]] || fail "Conflict: reconcile the existing Claude layout at $other"
    done
  done

  if [[ $mode == local && -z $project ]]; then
    bash "$peer/claude/render-claude-md.sh" > "$stage/CLAUDE.md"
    add_file "$stage/CLAUDE.md" "$root/CLAUDE.md" copy
    add_file "$peer/claude" "$config/skills/peer"
    return
  fi

  bash "$peer/claude/render-claude-md.sh" --cloud > "$stage/CLAUDE.md"
  add_file "$stage/CLAUDE.md" "$root/CLAUDE.md" copy
  for name in "${roles[@]}"; do
    src=$peer/claude/agents/$name.md
    out=$stage/peer-$name.md
    if [[ $mode == remote ]]; then
      rename_frontmatter "$name" "$src" | sed 's/^model: .*/model: inherit/' > "$out"
    else
      rename_frontmatter "$name" "$src" > "$out"
    fi
    add_file "$out" "$config/agents/peer-$name.md" copy
  done

  if [[ $mode == local ]]; then
    add_skills "$config/skills"
    return
  fi
  for name in "${skills[@]}"; do
    src=$peer/skills/$name
    out=$stage/skills/peer-$name
    mkdir -p "$out"
    render_skill "$name" "$src/SKILL.md" > "$out/SKILL.md"
    if [[ -d $src/references ]]; then
      mkdir "$out/references"
      cp "$src"/references/*.md "$out/references/"
    fi
  done
  add_skills "$config/skills" "$stage/skills" peer-
}
