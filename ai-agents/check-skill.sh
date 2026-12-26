# A checkout can contain every SKILL.md but omit a required reference.
check_skill() {
  local dir=$1 name=$2 file link
  [[ -d $dir && ! -L $dir && ! -L $dir/references ]] || fail "Invalid skill directory: $name"
  [[ -f $dir/SKILL.md && ! -L $dir/SKILL.md ]] || fail "Invalid skill: $name"
  grep -Fxq "name: $name" "$dir/SKILL.md" || fail "Missing skill name: $name"

  for file in "$dir/SKILL.md" "$dir"/references/*.md; do
    [[ ! -L $file ]] || fail "Linked reference: $file"
    [[ -f $file ]] || continue
    while IFS= read -r link; do
      [[ -f ${file%/*}/$link ]] || fail "Broken link in $file: $link"
    done < <(grep -Eo '\]\([.a-zA-Z0-9_/-]+\.md\)' "$file" | cut -c 3- | sed 's/)$//')
  done
}
