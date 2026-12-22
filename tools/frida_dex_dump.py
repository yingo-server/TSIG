#!/usr/bin/env python3
"""Attach to an Android process with Frida and dump every DEX image found in memory.

Usage:
  python3 tools/frida_dex_dump.py <pid> <out_dir>

Requires `frida` Python package (installed by frida-tools) and a running
frida-server on the device (`frida.get_usb_device()`).
"""
from __future__ import annotations

import os
import sys
import threading
import time

try:
    import frida
except Exception as exc:  # noqa: BLE001
    print(f"frida import failed: {exc}", file=sys.stderr)
    raise SystemExit(2)


def main() -> int:
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    target = sys.argv[1]
    out_dir = sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    agent_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "frida_dex_dump.js")
    source = open(agent_path, "r", encoding="utf-8").read()

    try:
        device = frida.get_usb_device(timeout=15)
    except Exception as exc:  # noqa: BLE001
        print(f"get_usb_device failed: {exc}", file=sys.stderr)
        return 3

    session = None
    try:
        try:
            pid = int(target)
            session = device.attach(pid)
        except ValueError:
            session = device.attach(target)
    except Exception as exc:  # noqa: BLE001
        print(f"attach failed: {exc}", file=sys.stderr)
        return 4

    done = threading.Event()
    dumped = {"count": 0}
    script = session.create_script(source)

    def on_message(message, data):
        if message.get("type") == "send":
            payload = message.get("payload") or {}
            kind = payload.get("type")
            if kind == "dex" and data is not None:
                path = os.path.join(out_dir, payload.get("name", f"dex_{dumped['count']}.dex"))
                with open(path, "wb") as fh:
                    fh.write(data)
                dumped["count"] += 1
                print(f"dumped {path} ({len(data)} bytes) from {payload.get('addr')}")
            elif kind == "done":
                print(f"scan done: {payload}")
                done.set()
            elif kind == "err":
                print(f"agent: {payload.get('msg')}")
        else:
            print(f"message: {message}")

    script.on("message", on_message)
    script.load()
    deadline = time.time() + 180
    while time.time() < deadline and not done.is_set():
        time.sleep(0.5)
    if not done.is_set():
        print("warning: scanner did not report completion within 180s; keeping partial results")
    try:
        session.detach()
    except Exception:
        pass
    print(f"total dumped: {dumped['count']}")
    return 0 if dumped["count"] > 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
