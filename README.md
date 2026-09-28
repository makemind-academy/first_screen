# first-screen

The screen arrives from the server as a resource; the counter moves the way the presses say and refuses to overrun; a reconnect resets it.

Article: [first-screen-in-ten-lines](https://makemind.dev/en/build/first-screen-in-ten-lines)

## What is here

- `screen_server/` — Dart MCP server (`mcp_server` from pub.dev). It holds the data and the tools and serves the app's pages as `ui://` resources.
- `ui/` — the screen file the server serves.
- `captures/` — screenshots taken from AppPlayer by `verify.py`.
- `verify.py`, `verify.sh` — the check.

## Open it in AppPlayer

Add a server app with command `dart`, arguments `run bin/server.dart`, working directory `screen_server/`. The screen is the file in `ui/`, served as a resource.

## Verify

```bash
bash verify.sh
```

Needs AppPlayer with the debug MCP on (see `tools/README.md`). The script builds what needs building, drives the player through the screens above, asserts the claim at the top of this file, and writes `captures/`.
