#!/usr/bin/python3
"""Phone probe: ask org.sailfishos.fingerprint1 to identify a finger and print what happens."""
import sys
from gi.repository import Gio, GLib

NAME = PATH = None
NAME, PATH, IFACE = "org.sailfishos.fingerprint1", "/org/sailfishos/fingerprint1", "org.sailfishos.fingerprint1"
bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
loop = GLib.MainLoop()


def call(method):
    r = bus.call_sync(NAME, PATH, IFACE, method, None, None, Gio.DBusCallFlags.NONE, 5000, None)
    return r.unpack()


def on_signal(_c, _s, _p, _i, signal, params):
    print("signal", signal, params.unpack(), flush=True)
    if signal in ("Identified", "Failed", "Aborted"):
        loop.quit()


bus.signal_subscribe(NAME, IFACE, None, PATH, None, Gio.DBusSignalFlags.NONE, on_signal)
print("state", call("GetState"), flush=True)
print("Identify ->", call("Identify"), flush=True)
GLib.timeout_add_seconds(int(sys.argv[1]) if len(sys.argv) > 1 else 20, loop.quit)
loop.run()
print("state", call("GetState"), flush=True)
