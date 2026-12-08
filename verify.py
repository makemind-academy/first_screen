#!/usr/bin/env python3
"""first-screen: the screen arrives from the server as a resource; the counter moves the way the presses say and refuses to overrun; a reconnect resets it."""
import os
import sys
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "tools"))
from appplayer import AppPlayer  # noqa: E402
from mcpclient import Server  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
SERVER = os.path.join(HERE, "screen_server")
CAP = os.path.join(HERE, "captures")
SERVER_ID = "com.makemind.sample.front_desk"

with Server(["dart", "run", "bin/server.dart"], cwd=SERVER) as s:
    screen = s.read("ui://app")
    assert screen["type"] == "page", "the screen must arrive as a resource"
    assert str(s.call("queue.state")["now"]) == "41"

ap = AppPlayer()
ap.register_server(SERVER_ID, "Front Desk", server_dir=SERVER)
ap.restart()
ap.open_server(SERVER_ID)
ap.wait_text("NOW SERVING")
ap.wait_text("41")
ap.shot(f"{CAP}/01_served.png")
for n in ("42", "43", "44"):             # three tickets taken: issued 44, 3 waiting
    ap.tap("Take a ticket")
    ap.wait_text(f"issued {n}")
ap.expect_text("3 waiting")
ap.tap("Call next")
ap.wait_text("2 waiting")
ap.tap("Call next")
ap.wait_text("1 waiting")
ap.expect_text("43")
ap.shot(f"{CAP}/02_called_twice.png")
ap.tap("Call next")                      # 43 -> 44, the last ticket
ap.wait_text("0 waiting")
ap.tap("Call next")                      # nothing left: refused, still 44
time.sleep(1.5)
ap.expect_text("44")
ap.expect_text("0 waiting")
ap.shot(f"{CAP}/03_refused.png")
ap.restart()                             # reconnect: a fresh server, the number did not survive
ap.open_server(SERVER_ID)
ap.wait_text("41")
ap.shot(f"{CAP}/04_reconnected.png")
print("first-screen: 10 lines of screen served not compiled, 41 -> 43, refused at the last ticket, reconnect reset it to 41")
