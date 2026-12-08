# first-screen

The screen arrives from the server as a resource; the counter moves the way the presses say and refuses to overrun; a reconnect resets it.

- Magazine: [Putting Up Your First Screen in Ten Lines](https://makemind.dev/en/build/first-screen-in-ten-lines)

## What is here

- `screen_server/` — Dart MCP server (`mcp_server` from pub.dev). It holds the counter and the tools and serves the screen file as the `ui://app` resource.
- `ui/` — the screen file the server serves.
- `captures/` — screenshots taken from AppPlayer by `verify.py`.
- `verify.py`, `verify.sh` — the check.

## Open it in AppPlayer

Find the full path of dart with `which dart`, then add a server app with that path as the command and `run <absolute path>/screen_server/bin/server.dart` as the arguments. AppPlayer started from the Dock or Finder does not find `dart` by name alone. The server finds its own files from where it is, so no working folder is needed. The screen is the file in `ui/`, served as a resource.

## Verify

```bash
bash verify.sh
```

Needs AppPlayer with the debug MCP on (see `tools/README.md`). The script counts that `ui/screen.json` is no longer than 10 lines, gets the server's packages and runs `dart analyze`, then opens the app in the player, takes three tickets and calls up to 44, checks that one more call is refused and the number stays at 44, reconnects to see it back at 41, and writes `captures/`.
