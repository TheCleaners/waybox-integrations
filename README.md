# waybox-integrations

Integration files for programs that go with
[Waybox](https://github.com/TheCleaners/waybox): panels, notification
daemons, launchers, wallpaper setters, input methods. Each tells Waybox's
settings program, *wbconf*, how to start the program, which options it
takes, and, for some, a settings page in Lua. The format is described in
[`waybox-integration(5)`](https://github.com/TheCleaners/waybox/wiki/waybox-integration.5),
and the [manual](https://github.com/TheCleaners/waybox/wiki/Companion-programs)
covers companion programs in general.

It also has agent integration files (`agents/`) for AI assistants: Claude
Code, Codex, Gemini CLI, GitHub Copilot CLI, Antigravity CLI, OpenClaw,
opencode, Crush and the Claude desktop app. Each tells wbconf how to add the
desktop's tools to that assistant (its own command, or its config file) and
how to start it with a question. The format is described under "Agent
integrations" in Waybox's
[agent tools documentation](https://github.com/TheCleaners/waybox/blob/master/doc/agent-tools.md).

These are for programs whose own package doesn't ship a file yet. When a
program ships its own, its file here is retired.

## Install

```
make install PREFIX=~/.local     # for one user
sudo make install                # for everyone (/usr/local)
```

The files go to `$PREFIX/share/waybox/integrations`, which wbconf reads,
and the agent files to `$PREFIX/share/agents/clients/fallback`. Waybox reads
those only for an assistant that describes itself nowhere else, so one that
ships its own file uses its own.
Installing one file by hand works too: copy it to
`~/.config/waybox/integrations/`. `make uninstall` removes what
`make install` put there.

## Check

```
make check CHECKER=waybox-check-integration WBCONF_LUA=/path/to/wbconf-lua
```

Every file is read as wbconf reads it, with `--strict` (agent files too,
with a checker built with glib). Each Lua page is run
in an empty home folder. The page tests in `tests/` then run against
wbconf-lua. Without `WBCONF_LUA`, pages and page tests are skipped. CI
builds both tools from Waybox's repository and runs this on every push.

## Adding a program

Add `integrations/ID.integration`, ID being the program's name, and its page
if it has one. Run `make check` before opening a pull request. Integration
files are data: wbconf shows the exact command before it runs or saves one.
Lua pages are code. wbconf runs each in a process of its own without Lua's
`io`, `os` or `require`, reading only the files its integration lists, and
writing or running only through requests wbconf carries out on save. It asks
before running a page that anyone but the system could have changed, such
as one installed into the home folder.

## Adding an assistant

Add `agents/APP_ID.ini`. APP_ID is the assistant's desktop file's name, or,
for a command-line assistant without one, its command's name. Check each
command it names against the assistant's own `--help`, and add it once for
real in a throwaway home folder (`HOME=$(mktemp -d)`) before opening a pull
request.

## License

MIT; see `LICENSE`.
