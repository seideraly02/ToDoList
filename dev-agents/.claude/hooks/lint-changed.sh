#!/bin/sh
# Formats and lints the file just edited, using commands from the AGENTS.md project passport.
# Silent when the passport has no command. Exit 2 returns errors to the agent.

root="${CLAUDE_PROJECT_DIR:-.}"
file=$(sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
[ -n "$file" ] && [ -f "$root/AGENTS.md" ] || exit 0

passport_command() {
  sed -n "s/^- $1: \`\(.*\)\`[[:space:]]*\$/\1/p" "$root/AGENTS.md" | head -n 1
}

run_step() {
  command=$(passport_command "$1")
  [ -n "$command" ] || return 0
  command=$(printf '%s' "$command" | sed "s|{file}|\"$file\"|g")
  if ! output=$(cd "$root" && sh -c "$command" 2>&1); then
    printf '%s: %s\n%s\n' "$1" "$file" "$output" >&2
    exit 2
  fi
}

case "$file" in
  *.ts|*.js|*.vue|*.html|*.scss|*.css|*.json) run_step "Форматтер"; run_step "Линтер файла" ;;
  *.php) run_step "Линтер PHP" ;;
  *.py|*.go|*.java|*.kt|*.cs|*.rb|*.rs) run_step "Линтер бэкенда" ;;
esac
exit 0
