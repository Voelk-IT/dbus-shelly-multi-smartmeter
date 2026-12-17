#!/bin/bash
# Richtet dbus-shelly-multi als Dienst ein (auch nach Firmware-Updates ueber /data/rc.local)
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
DAEMON_NAME=${SCRIPT_DIR##*/}

chmod 755 "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR/service/run" "$SCRIPT_DIR/service/log/run"
mkdir -p /var/log/$DAEMON_NAME

ln -sfn "$SCRIPT_DIR/service" "/service/$DAEMON_NAME"

filename=/data/rc.local
if [ ! -f $filename ]; then
    echo "#!/bin/bash" > $filename
    echo >> $filename
    chmod 755 $filename
fi
grep -qxF "$SCRIPT_DIR/install.sh" $filename || echo "$SCRIPT_DIR/install.sh" >> $filename

echo "Installiert. Oberflaeche: http://<IP des GX-Geraets>:8088"
