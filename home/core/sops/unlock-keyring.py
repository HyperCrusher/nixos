import sys
from pathlib import Path

from jeepney import DBusAddress, new_method_call
from jeepney.io.blocking import open_dbus_connection
from jeepney.wrappers import unwrap_msg

SERVICE = "org.freedesktop.Secret.Service"
INTERNAL = "org.gnome.keyring.InternalUnsupportedGuiltRiddenInterface"
LABEL = "org.freedesktop.Secret.Collection.Label"

daemon = DBusAddress("/org/freedesktop/secrets", "org.freedesktop.secrets")
password = Path(sys.argv[1]).read_bytes().rstrip(b"\n")

with open_dbus_connection() as bus:
    def call(interface, method, signature, *args):
        address = daemon.with_interface(interface)
        message = new_method_call(address, method, signature, args)
        return unwrap_msg(bus.send_and_get_reply(message))

    _, session = call(SERVICE, "OpenSession", "sv", "plain", ("s", ""))
    secret = (session, b"", password, "text/plain")
    keyring, = call(SERVICE, "ReadAlias", "s", "default")

    if keyring == "/":
        keyring, = call(
            INTERNAL, "CreateWithMasterPassword", "a{sv}(oayays)",
            {LABEL: ("s", "Default")}, secret
        )
        call(SERVICE, "SetAlias", "so", "default", keyring)
    else:
        call(
            INTERNAL, "UnlockWithMasterPassword", "o(oayays)",
            keyring, secret
        )
