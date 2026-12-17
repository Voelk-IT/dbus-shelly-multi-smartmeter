# dbus-shelly-multi-smartmeter

**Mehrere Shelly-Energiezähler für Victron Venus OS (Cerbo GX, Ekrano GX, Raspberry Pi) –
ein Projekt von [Völk-Solar](https://voelk-solar.de).**

Der Treiber liest mehrere Shelly-Zähler im Netzwerk aus und rechnet sie zu
**virtuellen Zählern** zusammen, die im GX-Gerät als Netzzähler, PV-Wechselrichter oder
AC-Last erscheinen. Eingerichtet wird alles direkt im Menü des GX-Geräts, in der
klassischen wie in der neuen Oberfläche. Es muss keine Datei von Hand bearbeitet werden,
IP-Adressen und Zuordnungen sind nirgends fest im Code hinterlegt.

![Geräteliste eines Cerbo GX mit dem virtuellen Shelly-Zähler](docs/gx-geraeteliste.png)

**Ausführliche Schritt-für-Schritt-Anleitung: [ANLEITUNG.md](ANLEITUNG.md)**

## Wofür ist das gut?

- Der Hausanschluss wird nicht an einer Stelle gemessen, sondern an mehreren
  (z. B. Haus und Nebengebäude, getrennte Unterverteilungen). Der virtuelle Zähler bildet
  daraus eine Summe je Phase: positiv bedeutet Bezug, negativ Einspeisung.
- Ein Messpunkt soll abgezogen statt addiert werden. Jeder Shelly geht mit `+` oder `−`
  in die Summe ein.
- Mehrere einphasige Shellys sollen zusammen einen dreiphasigen Zähler ergeben.

## Funktionen

- Bis zu 8 Shellys und 4 virtuelle Zähler, einstellbar im GX-Menü
- „Verbindung testen“ zeigt Modell und Messkanäle des Shelly
- Unterstützte Geräte:
  - Gen2/Gen3 dreiphasig: Shelly Pro 3EM, Shelly 3EM-63
  - Gen2/Gen3 mit Einzelkanälen: Shelly Pro EM, Pro 3EM im Monophase-Profil
  - Gen1: Shelly 3EM, Shelly EM
- Virtuelle Zähler mit Rolle Netzzähler, PV-Wechselrichter oder AC-Last
- Vorzeichen je Shelly umkehrbar (Stromwandler verkehrt herum montiert)
- Jeder Shelly kann zusätzlich als eigenes Gerät im GX erscheinen
- Eigene kWh-Zählung der virtuellen Zähler (saldierend), übersteht Neustarts
- Passwortgeschützte Shellys (Digest bei Gen2/Gen3, Basic bei Gen1)
- Übersteht Firmware-Updates des GX-Geräts (`/data/rc.local`)

## Voraussetzungen

- Root-Zugang per SSH.
- Wo das Menü erscheint, hängt von Oberfläche und Firmware ab:

| Oberfläche | Menü | Touch-Display | Remote Console / VRM |
|---|---|---|---|
| Klassisch (gui-v1) | Einstellungen → Shelly-Zähler | ja | ja |
| Neu (gui-v2 bis 1.4.0, ab Venus OS v3.70~45) | Einstellungen → Integrationen → UI Plugins | ja | nein, Victron lädt Plugins dort nur am Gerät |
| Neu (gui-v2 ab 1.4.1) | Einstellungen → Integrationen → UI Plugins | ja | laut Victron ja |

Victron hat den Plugin-Weg der neuen Oberfläche mehrfach umgebaut und bezeichnet ihn noch
nicht als offiziell freigegeben. Deshalb liegen zwei Fassungen des Plugins bei; die
Oberfläche lädt die zu ihrer Version passende. Unabhängig von jeder Oberfläche und
Firmware funktioniert nur die optionale Weboberfläche weiter unten.

## Installation

Per SSH als `root` auf dem GX-Gerät:

```
wget https://github.com/Voelk-IT/dbus-shelly-multi-smartmeter/archive/refs/heads/main.zip -O /tmp/dbus-shelly-multi.zip
unzip -o /tmp/dbus-shelly-multi.zip -d /tmp
mkdir -p /data/dbus-shelly-multi
cp -r /tmp/dbus-shelly-multi-smartmeter-main/* /data/dbus-shelly-multi/
bash /data/dbus-shelly-multi/install.sh
rm -r /tmp/dbus-shelly-multi.zip /tmp/dbus-shelly-multi-smartmeter-main
```

Die Oberfläche des GX-Geräts startet dabei einmal neu. Danach gibt es in der klassischen
Oberfläche ganz unten in den Einstellungen den Punkt **Shelly-Zähler**, in der neuen
Oberfläche den Eintrag unter **Einstellungen → Integrationen → UI Plugins**.

Sehr neue Firmware verwaltet Plugins über Victrons App-Verwaltung (`vam`). Dafür liegt
das fertige Paket `dist/VoelkSolar.gxa` bei: `vam add /data/dbus-shelly-multi/dist/VoelkSolar.gxa`,
danach `vam enable VoelkSolar`. Der Treiber selbst wird weiterhin mit `install.sh` eingerichtet.

Ein Update läuft genauso; die eigene Konfiguration (`config.json`, `state.json`) bleibt
erhalten. Anschließend `/data/dbus-shelly-multi/restart.sh` ausführen.

## Einrichtung im GX-Menü

Die klassische Oberfläche wählt einen Eintrag mit dem ersten Antippen aus und öffnet ihn
mit dem zweiten. In der neuen Oberfläche sind die Seiten gleich aufgebaut.

1. **Shelly-Zähler → Shelly 1**: IP-Adresse eintragen, „Verbindung testen“
   drücken, bei Bedarf Name, Messart und Vorzeichen einstellen.
2. **Virtueller Zähler 1**: Rolle wählen und für jeden Shelly festlegen, ob er addiert,
   abgezogen oder nicht berücksichtigt wird.
3. Zurück auf der ersten Seite **Änderungen übernehmen** drücken. Erst dann wird gespeichert;
   der Dienst startet neu und liefert rund zwei Sekunden keine Werte.

| Eintrag in den Einstellungen | Shelly-Seite mit Verbindungstest | Virtueller Zähler in der Geräteliste |
|---|---|---|
| ![Einstellungsmenü des GX-Geräts mit dem Eintrag Shelly-Zähler](docs/gx-einstellungen.png) | ![Seite eines Shelly mit Name, IP-Adresse und Ergebnis des Verbindungstests](docs/gx-shelly-seite.png) | ![Geräteliste mit dem virtuellen Zähler und seiner aktuellen Leistung](docs/gx-geraeteliste.png) |

*Aufnahmen aus der Remote Console eines Cerbo GX mit Venus OS v3.80~39 und einem Shelly 3EM.*

| Übersicht | Virtuellen Zähler zusammenstellen |
|---|---|
| ![Menü Shelly-Zähler mit virtuellen Zählern und Shellys](docs/gx-menue-uebersicht.png) | ![Menüseite eines virtuellen Zählers mit Auswahl der Shellys](docs/gx-menue-virtueller-zaehler.png) |

*Diese beiden Bilder sind Schemadarstellungen mit Beispieldaten, gekürzt und keine Aufnahmen
vom Gerät. Auf dem GX-Gerät wird die Liste gescrollt.*

Hinter jedem Eintrag steht der aktuelle Zustand: die Leistung in Watt, `frei`, `geändert`
(noch nicht übernommen), `aus`, `offline` oder `abgemeldet`.

## Verwendung mit ESS

Ein virtueller Zähler mit Rolle „Netzzähler“ kann als externer Zähler für ESS dienen
(ESS → Netzmessung → Externer Zähler). Dabei beachten:

- Antwortet ein Shelly länger als 5 Sekunden nicht, meldet sich der virtuelle Zähler vom
  D-Bus ab, so wie ein abgesteckter Victron-Zähler. Sobald alle Shellys wieder antworten,
  meldet er sich von selbst wieder an. Für ESS die Einstellung „Zähler abmelden“ beibehalten.
- Die Werte kommen per HTTP-Abfrage und sind langsamer als ein verkabelter Victron-Zähler.
  Für ESS ein Abfrageintervall von 500 ms einstellen und die Shellys möglichst per LAN anbinden.
- Das Verhalten der eigenen Anlage bei Zählerausfall vor dem Dauerbetrieb testen.
- Dies ist kein offiziell von Victron unterstützter Zähler und keine geeichte Messung.

## Betrieb

| Aufgabe | Befehl |
|---|---|
| Protokoll ansehen | `tail -f /var/log/dbus-shelly-multi/current \| tai64nlocal` |
| Dienst neu starten | `/data/dbus-shelly-multi/restart.sh` |
| Entfernen (stellt das Menü wieder her) | `/data/dbus-shelly-multi/uninstall.sh` |

Weitere Hinweise:

- Jede Geräte-Instanz darf im System nur einmal vorkommen. Vorbelegt sind 40 bis 43 für die
  virtuellen Zähler und 50 bis 57 für Shellys als eigenes Gerät.
- Der Menüpunkt wird in `PageSettings.qml` der Oberfläche eingetragen. Nach einem
  Firmware-Update trägt `install.sh` ihn beim nächsten Start von selbst wieder ein.
  Der Eintrag lädt die Seiten erst beim Öffnen, das übrige Einstellungsmenü hängt nicht
  von den Dateien dieses Treibers ab.
- Der Treiber stellt für das Menü den D-Bus-Dienst `com.victronenergy.shellymulti` bereit.
- Das Plugin der neuen Oberfläche wird über `/data/apps/enabled/dbus-shelly-multi` eingebunden.
  Die Quelltexte der Seiten liegen in `gui-v2-src/`, übersetzt mit Victrons
  `gui-v2-plugin-compiler.py` nach `gx-app/gui-v2/`.
- Testbetrieb ohne Venus OS: `python3 dbus-shelly-multi.py --no-dbus`

## Optionale Weboberfläche

Zusätzlich zum GX-Menü gibt es eine Weboberfläche. Sie ist ab Werk ausgeschaltet und
funktioniert unabhängig von Oberfläche und Firmware-Version.
Zum Einschalten in `/data/dbus-shelly-multi/config.json` unter `settings` den Wert
`"http_port": 8088` setzen und den Dienst neu starten, dann `http://<IP des GX-Geräts>:8088`
öffnen. Ohne dort gesetztes Passwort kann jeder im Netzwerk die Seite bedienen.

![Weboberfläche mit zwei virtuellen Zählern und drei Shellys](docs/uebersicht.png)

*Weboberfläche mit Beispieldaten.*

| Shelly hinzufügen | Virtuellen Zähler zusammenstellen |
|---|---|
| ![Dialog zum Hinzufügen eines Shelly mit Verbindungstest](docs/shelly-hinzufuegen.png) | ![Dialog für einen virtuellen Zähler mit Auswahl der Shellys und Vorzeichen](docs/virtueller-zaehler.png) |

## Stand

- **Auf einem GX-Gerät gelaufen:** Venus OS v3.80~39 mit der klassischen Oberfläche und einem
  Shelly 3EM (Gen1). Menü, Verbindungstest, Speichern und der virtuelle Zähler in der
  Geräteliste funktionieren dort.
- **Mit simulierten Shellys geprüft:** Gen2/Gen3-Geräte (Pro 3EM, Pro EM), Ausfall und Rückkehr
  eines Shelly, kWh-Zählung, mit Victrons `velib_python` auf einem Test-D-Bus.
- **Noch nicht auf einem Gerät gelaufen:** das Plugin der neuen Oberfläche (gui-v2) und das
  Verhalten zusammen mit ESS.

Rückmeldungen aus echten Anlagen sind willkommen, am besten als Issue.

## Lizenz und Haftung

[MIT-Lizenz](LICENSE): Jeder darf die Software kostenlos nutzen, verändern und weitergeben,
auch gewerblich. Einzige Bedingung ist, dass der Lizenz- und Urheberhinweis erhalten bleibt.

Die Nutzung erfolgt auf eigene Verantwortung, ohne Gewährleistung. Arbeiten an elektrischen
Anlagen gehören in die Hände einer Elektrofachkraft.

Dieses Projekt steht in keiner Verbindung zu Victron Energy oder Shelly. Die Idee geht auf
[dbus-shelly-pro-3em-smartmeter](https://github.com/funkmaster86/dbus-shelly-pro-3em-smartmeter)
und [dbus-shelly-3em-smartmeter](https://github.com/fabian-lauer/dbus-shelly-3em-smartmeter) zurück.
