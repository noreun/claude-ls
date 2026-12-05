# claude-ls

After a few weeks of tmux panes and VS Code windows I had Claude Code sessions running that I didn't remember starting, sometimes two in the same folder editing the same files. `claude-ls` lists every running session on the machine with where it lives and the first line of Claude's last reply, so you can tell which is which before you start another one.

```
$ claude-ls
287605   idle    bg:1  Sat 06:26  vscode                     fable-5-2  /home/me/projects/model
         The sweep is done for both settings. The larger kernel wins at every size, and the jobs for the next round are q
114937   idle    -     Thu 16:29  vscode                     fable-5-2  /home/me/projects/model
         The baseline can't replace the calibration step: every variant I tried is about twice the error of the calibrat
3243482  idle    -     Thu 19:39  tmux cluster:0.0           opus       /home/me/.claude/skills/slurm
         I put the fix in the tool rather than the usage guide, and it's already working. The first dispatch round now
```

The columns are PID, status, background jobs, last update, where the session runs (tmux pane, VS Code or terminal), model and folder. The second line is the start of Claude's last reply. Sessions are listed most recently active first. `claude-ls 114937 287605` shows only those PIDs.

`bg:N` counts the processes the session started, such as a monitoring loop or a long shell command. Claude Code reports a session as `idle` as soon as its turn ends, even when a job it started keeps running, so `idle` with `bg:1` means "waiting for you, but still doing something".

## Install

It's a shell function, so you load it from your `~/.bashrc`:

```bash
git clone https://github.com/noreun/claude-ls.git ~/claude-ls
echo 'source ~/claude-ls/claude-ls.sh' >> ~/.bashrc
source ~/.bashrc
claude-ls
```

Needs Linux, bash and `jq`. tmux is optional. It reads `/proc` and uses GNU `date` and `find`, so it won't run on macOS as is.

## How it works

Every running Claude Code process writes a small file to `~/.claude/sessions/<pid>.json` with its session ID, folder, status, entry point (CLI or IDE extension) and tmux pane. `claude-ls` reads those files, skips any whose process is gone, and opens the matching transcript in `~/.claude/projects/` to get the model and the last reply.

The registry format isn't documented, so a Claude Code update can break this. It was written against Claude Code 2.1.33x.

## Tips

Switching conversations in the VS Code extension's dropdown doesn't end the previous conversation's process. Each switch can leave an idle `claude` behind, which is how they pile up. `kill <pid>` is safe for an idle one without background jobs, and the conversation stays in the extension's history.

If you want two agents on one repo, give each its own git worktree (`git worktree add ../repo-feature feature-branch`). Git refuses to check out the same branch twice, which keeps them apart.

## Similar tools

[cctop](https://github.com/montanaflynn/cctop) is a live terminal UI over the same registry, with kill from the list. `claude agents` (built into Claude Code) lists background sessions only.

## License

MIT
