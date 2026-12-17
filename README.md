# dbus-shelly-multi-smartmeter

**Mehrere Shelly-Energiezähler für Victron Venus OS (Cerbo GX, Ekrano GX, Raspberry Pi) –
ein Projekt von [Völk-Solar](https://voelk-solar.de).**

Der Treiber liest beliebig viele Shelly-Zähler im Netzwerk aus und rechnet sie zu
**virtuellen Zählern** zusammen, die im GX-Gerät als Netzzähler, PV-Wechselrichter oder
AC-Last erscheinen. Eingerichtet wird alles über eine Weboberfläche. Es muss keine Datei
von Hand bearbeitet werden, IP-Adressen und Zuordnungen sind nirgends fest im Code hinterlegt.

![Übersicht der Weboberfläche mit zwei virtuellen Zählern und drei Shellys](docs/uebersicht.png)

*Weboberfläche mit Beispieldaten: oben die virtuellen Zähler, darunter die einzelnen Shellys mit Live-Werten.*

## Wofür ist das gut?

- Der Hausanschluss wird nicht an einer Stelle gemessen, sondern an mehreren
  (z. B. Haus und Nebengebäude, getrennte Unterverteilungen). Der virtuelle Zähler bildet
  daraus eine Summe je Phase: positiv bedeutet Bezug, negativ Einspeisung.
- Ein Messpunkt soll abgezogen statt addiert werden. Jeder Shelly geht mit `+` oder `−`
  in die Summe ein.
- Mehrere einphasige Shellys sollen zusammen einen dreiphasigen Zähler ergeben.

## Funktionen

- Beliebig viele Shellys, Verwaltung im Browser unter `http://<IP des GX-Geräts>:8088`
- „Verbindung testen“ erkennt Modell und Messkanäle
- Unterstützte Geräte:
  - Gen2/Gen3 dreiphasig: Shelly Pro 3EM, Shelly 3EM-63
  - Gen2/Gen3 mit Einzelkanälen: Shelly Pro EM, Pro 3EM im Monophase-Profil
  - Gen1: Shelly 3EM, Shelly EM
- Beliebig viele virtuelle Zähler mit Rolle Netzzähler, PV-Wechselrichter oder AC-Last
- Vorzeichen je Shelly umkehrbar (Stromwandler verkehrt herum montiert)
- Jeder Shelly kann zusätzlich als eigenes Gerät im GX erscheinen
- Eigene kWh-Zählung der virtuellen Zähler (saldierend), übersteht Neustarts
- Passwortgeschützte Shellys (Digest bei Gen2/Gen3, Basic bei Gen1)
- Optionales Passwort für die Weboberfläche
- Übersteht Firmware-Updates des GX-Geräts (`/data/rc.local`)

## Installation

Per SSH als `root` auf dem GX-Gerät:

```
wget https://github.com/Voelk-IT/dbus-shelly-multi-smartmeter/archive/refs/heads/main.zip -O /tmp/dbus-shelly-multi.zip
unzip /tmp/dbus-shelly-multi.zip -d /tmp
mkdir -p /data/dbus-shelly-multi
cp -r /tmp/dbus-shelly-multi-smartmeter-main/* /data/dbus-shelly-multi/
bash /data/dbus-shelly-multi/install.sh
rm -r /tmp/dbus-shelly-multi.zip /tmp/dbus-shelly-multi-smartmeter-main
```

Danach im Browser `http://<IP des GX-Geräts>:8088` öffnen.

Ein Update läuft genauso; die eigene Konfiguration (`config.json`, `state.json`) bleibt
dabei erhalten. Anschließend `/data/dbus-shelly-multi/restart.sh` ausführen.

## Einrichtung

1. **Shelly hinzufügen**: Name und IP-Adresse eintragen, „Verbindung testen“ drücken.
2. **Virtuellen Zähler anlegen**: Rolle wählen und die Shellys ankreuzen, die addiert oder
   abgezogen werden sollen.
3. **Speichern und übernehmen**: schreibt die Konfiguration und startet den Dienst neu
   (rund zwei Sekunden ohne Werte).

| Shelly hinzufügen | Virtuellen Zähler zusammenstellen |
|---|---|
| ![Dialog zum Hinzufügen eines Shelly mit Verbindungstest](docs/shelly-hinzufuegen.png) | ![Dialog für einen virtuellen Zähler mit Auswahl der Shellys und Vorzeichen](docs/virtueller-zaehler.png) |

## Verwendung mit ESS

Ein virtueller Zähler mit Rolle „Netzzähler“ kann als externer Zähler für ESS dienen
(ESS → Netzmessung → Externer Zähler). Dabei beachten:

- Antwortet ein Shelly länger als 5 Sekunden nicht, meldet sich der virtuelle Zähler vom
  D-Bus ab, so wie ein abgesteckter Victron-Zähler. Sobald alle Shellys wieder antworten,
  meldet er sich von selbst wieder an. Für ESS die Einstellung „Zähler im GX abmelden“
  beibehalten.
- Die Werte kommen per HTTP-Abfrage und sind langsamer als ein verkabelter Victron-Zähler.
  Für ESS ein Abfrageintervall von 500 ms einstellen und die Shellys möglichst per LAN anbinden.
- Das Verhalten der eigenen Anlage bei Zählerausfall vor dem Dauerbetrieb testen.
- Dies ist kein offiziell von Victron unterstützter Zähler und keine geeichte Messung.

## Betrieb

| Aufgabe | Befehl |
|---|---|
| Protokoll ansehen | `tail -f /var/log/dbus-shelly-multi/current \| tai64nlocal` |
| Dienst neu starten | `/data/dbus-shelly-multi/restart.sh` |
| Entfernen | `/data/dbus-shelly-multi/uninstall.sh` |
| Port ändern | in der Oberfläche oder `"http_port"` in `config.json` |

Weitere Hinweise:

- Jede Geräte-Instanz darf im System nur einmal vorkommen. Die Oberfläche schlägt freie
  Nummern ab 40 vor.
- Das Oberflächen-Passwort wird per HTTP Basic übertragen, also unverschlüsselt im lokalen
  Netz. Der Benutzername ist beliebig.
- Testbetrieb ohne Venus OS: `python3 dbus-shelly-multi.py --no-dbus`

## Stand

Getestet mit simulierten Shellys und Victrons `velib_python` auf einem Test-D-Bus.
Rückmeldungen aus echten Anlagen sind willkommen, am besten als Issue.

## Lizenz und Haftung

[MIT-Lizenz](LICENSE): Jeder darf die Software kostenlos nutzen, verändern und weitergeben,
auch gewerblich. Einzige Bedingung ist, dass der Lizenz- und Urheberhinweis erhalten bleibt.

Die Nutzung erfolgt auf eigene Verantwortung, ohne Gewährleistung. Arbeiten an elektrischen
Anlagen gehören in die Hände einer Elektrofachkraft.

Dieses Projekt steht in keiner Verbindung zu Victron Energy oder Shelly. Die Idee geht auf
[dbus-shelly-pro-3em-smartmeter](https://github.com/funkmaster86/dbus-shelly-pro-3em-smartmeter)
und [dbus-shelly-3em-smartmeter](https://github.com/fabian-lauer/dbus-shelly-3em-smartmeter) zurück.
