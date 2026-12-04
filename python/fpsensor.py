#!/usr/bin/python3
"""Wait for one finger on the sensor through org.sailfishos.fingerprint1.

Run as its own process (backend.py starts it): inside PyOtherSide's worker thread the
service's signals never arrived, in a plain main loop they do.
Exit code: 0 identified, 1 failed / aborted / timed out, 2 sensor busy (or other error)."""
import sys
from gi.repository import Gio, GLib

NAME, PATH = "org.sailfishos.fingerprint1", "/org/sailfishos/fingerprint1"


def main(seconds):
    bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
    loop, result = GLib.MainLoop(), []

    def on_signal(_c, _s, _p, _i, signal, _params):
        if signal in ("Identified", "Failed", "Aborted"):
            result.append(signal == "Identified")
            loop.quit()

    bus.signal_subscribe(NAME, NAME, None, PATH, None, Gio.DBusSignalFlags.NONE, on_signal)
    code = bus.call_sync(NAME, PATH, NAME, "Identify", None, GLib.VariantType("(i)"),
                         Gio.DBusCallFlags.NONE, 5000, None).unpack()[0]
    if code != 0:
        print("fingerprint sensor busy (code %d)" % code, file=sys.stderr)
        return 2
    GLib.timeout_add_seconds(seconds, loop.quit)
    loop.run()
    if not result:                        # timed out: free the sensor for the lock screen
        bus.call_sync(NAME, PATH, NAME, "Abort", None, None, Gio.DBusCallFlags.NONE, 5000, None)
    return 0 if result and result[0] else 1


if __name__ == "__main__":
    try:
        sys.exit(main(int(sys.argv[1]) if len(sys.argv) > 1 else 30))
    except GLib.Error as err:
        print(err.message, file=sys.stderr)
        sys.exit(3 if "ServiceUnknown" in str(err) else 2)
