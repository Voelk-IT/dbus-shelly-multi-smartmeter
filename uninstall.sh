#!/bin/bash
# Stoppt den Dienst und entfernt den Autostart. Der Ordner selbst bleibt liegen.
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
DAEMON_NAME=${SCRIPT_DIR##*/}

svc -d "/service/$DAEMON_NAME" "/service/$DAEMON_NAME/log" 2>/dev/null
rm -f "/service/$DAEMON_NAME"
pkill -f "supervise $DAEMON_NAME" 2>/dev/null
pkill -f "$SCRIPT_DIR/dbus-shelly-multi.py" 2>/dev/null
[ -f /data/rc.local ] && sed -i "\|$SCRIPT_DIR/install.sh|d" /data/rc.local
echo "Deinstalliert."
