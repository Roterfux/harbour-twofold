#!/usr/bin/python3
"""Phone probe: log the fingerprint service's state changes and signals for N seconds."""
import sys
import time
from gi.repository import Gio, GLib

NAME, PATH = "org.sailfishos.fingerprint1", "/org/sailfishos/fingerprint1"
bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
loop = GLib.MainLoop()


def log(*what):
    print(time.strftime("%H:%M:%S"), *what, flush=True)


bus.signal_subscribe(NAME, NAME, None, PATH, None, Gio.DBusSignalFlags.NONE,
                     lambda _c, _s, _p, _i, sig, params: log("signal", sig, params.unpack()))
GLib.timeout_add_seconds(int(sys.argv[1]) if len(sys.argv) > 1 else 120, loop.quit)
log("watching")
loop.run()
log("done")
