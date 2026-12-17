#!/bin/bash
# Richtet dbus-shelly-multi ein: Dienst, Menue im GX-Geraet (klassische Oberflaeche)
# und Autostart nach Firmware-Updates (ueber /data/rc.local).
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
DAEMON_NAME=${SCRIPT_DIR##*/}
QML_DIR=/opt/victronenergy/gui/qml

chmod 755 "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR/service/run" "$SCRIPT_DIR/service/log/run"
mkdir -p /var/log/$DAEMON_NAME

# --- Dienst ---------------------------------------------------------------
ln -sfn "$SCRIPT_DIR/service" "/service/$DAEMON_NAME"

# --- Menue "Einstellungen -> Shelly-Zaehler" --------------------------------
install_menu() {
    if [ ! -f "$QML_DIR/PageSettings.qml" ]; then
        echo "Klassische Oberflaeche (gui-v1) nicht gefunden - Menue wird nicht eingebaut."
        return
    fi
    local need=0
    for f in "$SCRIPT_DIR"/qml/*.qml; do
        cmp -s "$f" "$QML_DIR/$(basename "$f")" || need=1
    done
    grep -q "dbus-shelly-multi BEGIN" "$QML_DIR/PageSettings.qml" || need=1
    [ $need -eq 0 ] && return

    # Das Systemlaufwerk ist ab Werk schreibgeschuetzt.
    if [ -x /opt/victronenergy/swupdate-scripts/remount-rw.sh ]; then
        /opt/victronenergy/swupdate-scripts/remount-rw.sh
    fi
    if ! cp "$SCRIPT_DIR"/qml/*.qml "$QML_DIR/"; then
        echo "Menue-Dateien konnten nicht kopiert werden - Menue wird nicht eingebaut."
        return
    fi
    [ -f "$QML_DIR/PageSettings.qml.shellymulti-orig" ] || cp "$QML_DIR/PageSettings.qml" "$QML_DIR/PageSettings.qml.shellymulti-orig"
    python3 "$SCRIPT_DIR/menu-patch.py" add "$QML_DIR/PageSettings.qml" || return

    # Oberflaeche neu starten, damit der Menuepunkt erscheint
    if [ -e /service/gui ]; then
        svc -t /service/gui
    elif [ -e /service/start-gui ]; then
        svc -t /service/start-gui
    fi
    echo "Menue eingebaut: Einstellungen -> Shelly-Zaehler (ganz unten)"
}
install_menu

# --- nach Firmware-Updates wieder einrichten -------------------------------
filename=/data/rc.local
if [ ! -f $filename ]; then
    echo "#!/bin/bash" > $filename
    echo >> $filename
    chmod 755 $filename
fi
grep -qxF "$SCRIPT_DIR/install.sh" $filename || echo "$SCRIPT_DIR/install.sh" >> $filename

echo "Installiert."
