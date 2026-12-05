# claude-ls: see every running Claude Code session on this machine, with where it runs and the start of Claude's last reply.
# Source this file from ~/.bashrc:   source ~/path/to/claude-ls.sh
# Needs: Linux (/proc), bash, jq, GNU date/find, procps (pgrep). tmux is optional.

# List running Claude Code sessions from Claude Code's own registry (~/.claude/sessions/<pid>.json).
# Line 1: pid, status, background jobs, last update, where it runs, model, folder.
# Line 2: first line of Claude's last reply, so you can tell the sessions apart.
# Optional arguments: PIDs to show (default: all).
claude-ls() {
  local f p st sid cwd name status entry tmx upd where tr line model bg n=0
  for f in $(ls -t ~/.claude/sessions/*.json 2>/dev/null); do
    p=$(jq -r '.pid' "$f"); [ -d /proc/$p ] || continue
    [ $# -gt 0 ] && [[ " $* " != *" $p "* ]] && continue
    # skip leftover files whose PID was reused by another process
    st=$(jq -r '.procStart // empty' "$f")
    [ -n "$st" ] && [ "$st" != "$(awk '{print $22}' /proc/$p/stat)" ] && continue
    IFS=$'\t' read -r sid cwd name status entry tmx upd < <(jq -r '[.sessionId, .cwd, (.name // "-"), (.status // "-"), (.entrypoint // "-"), (.tmux // "-"), ((.updatedAt // 0) / 1000 | floor)] | @tsv' "$f")
    if [ "$tmx" != "-" ]; then
      where="tmux $(tmux display -p -t "${tmx##*.}" '#{session_name}:#{window_index}.#{pane_index}' 2>/dev/null || echo "${tmx%%:*}")"
    elif [ "$entry" = "claude-vscode" ]; then where="vscode"
    else where="$entry"; fi
    # child processes = shell commands or background jobs the session started
    bg=$(pgrep -P "$p" | wc -l); [ "$bg" -gt 0 ] && bg="bg:$bg" || bg="-"
    tr="$HOME/.claude/projects/$(sed 's/[^a-zA-Z0-9]/-/g' <<<"$cwd")/$sid.jsonl"
    [ -f "$tr" ] || tr=$(find ~/.claude/projects -name "$sid.jsonl" 2>/dev/null | head -1)
    model="-"; line=""
    if [ -n "$tr" ]; then
      model=$(jq -rs '[.[] | select(.type=="assistant") | .message.model // empty] | last // "-" | sub("^claude-"; "")' "$tr" 2>/dev/null)
      line=$(jq -rs '[.[] | select(.type=="assistant") | .message.content[]? | select(.type=="text") | .text] | last // "" | split("\n")[0] | .[0:110]' "$tr" 2>/dev/null)
    fi
    printf "%-8s %-7s %-5s %-10s %-26s %-10s %s\n         %s\n" "$p" "$status" "$bg" "$(date -d @"$upd" '+%a %H:%M')" "$where" "$model" "$cwd" "${line:-(no reply yet)}"
    n=$((n + 1))
  done
  [ "$n" -eq 0 ] && echo "no running Claude Code sessions"
}
