// dbus-shelly-multi: Menue fuer die klassische Oberflaeche (gui-v1) des GX-Geraets.
// Diese Datei wird von install.sh nach /opt/victronenergy/gui/qml kopiert.
import QtQuick 1.1
import com.victron.velib 1.0
import "utils.js" as Utils

MbPage {
	id: root
	title: "Shelly-Zähler"

	property string svc: "com.victronenergy.shellymulti"
	property string qmlDir: "/opt/victronenergy/gui/qml/"
	property VBusItem statusItem: VBusItem { bind: Utils.path(svc, "/Status") }
	property VBusItem dirtyItem: VBusItem { bind: Utils.path(svc, "/Dirty") }
	property VBusItem applyItem: VBusItem { bind: Utils.path(svc, "/Apply") }
	property VBusItem discardItem: VBusItem { bind: Utils.path(svc, "/Discard") }
	property bool running: statusItem.valid
	property bool dirty: dirtyItem.valid && dirtyItem.value === 1

	model: VisibleItemModel {
		MbItemText {
			text: root.running ? statusItem.value : "Der Dienst dbus-shelly-multi läuft nicht."
			wrapMode: Text.WordWrap
			horizontalAlignment: Text.AlignHCenter
		}

		MbOK {
			description: "Änderungen übernehmen"
			value: "Speichern"
			show: root.dirty
			writeAccessLevel: User.AccessUser
			onClicked: applyItem.setValue(1)
		}

		MbOK {
			description: "Änderungen verwerfen"
			value: "Verwerfen"
			show: root.dirty
			writeAccessLevel: User.AccessUser
			onClicked: discardItem.setValue(1)
		}

		MbItemText {
			text: "Virtuelle Zähler (Summe mehrerer Shellys) - Eintrag auswählen, dann drücken"
			show: root.running
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Virtuals/0/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Virtueller Zähler 1"
			item.bind: Utils.path(root.svc, "/Virtuals/0/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiVirtual.qml", { slotIndex: 0 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Virtuals/1/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Virtueller Zähler 2"
			item.bind: Utils.path(root.svc, "/Virtuals/1/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiVirtual.qml", { slotIndex: 1 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Virtuals/2/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Virtueller Zähler 3"
			item.bind: Utils.path(root.svc, "/Virtuals/2/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiVirtual.qml", { slotIndex: 2 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Virtuals/3/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Virtueller Zähler 4"
			item.bind: Utils.path(root.svc, "/Virtuals/3/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiVirtual.qml", { slotIndex: 3 })
		}

		MbItemText {
			text: "Shelly-Zähler"
			show: root.running
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/0/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 1"
			item.bind: Utils.path(root.svc, "/Meters/0/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 0 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/1/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 2"
			item.bind: Utils.path(root.svc, "/Meters/1/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 1 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/2/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 3"
			item.bind: Utils.path(root.svc, "/Meters/2/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 2 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/3/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 4"
			item.bind: Utils.path(root.svc, "/Meters/3/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 3 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/4/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 5"
			item.bind: Utils.path(root.svc, "/Meters/4/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 4 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/5/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 6"
			item.bind: Utils.path(root.svc, "/Meters/5/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 5 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/6/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 7"
			item.bind: Utils.path(root.svc, "/Meters/6/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 6 })
		}

		MbSubMenu {
			property VBusItem nameItem: VBusItem { bind: Utils.path(root.svc, "/Meters/7/Name") }
			description: nameItem.valid && nameItem.value !== "" ? nameItem.value : "Shelly 8"
			item.bind: Utils.path(root.svc, "/Meters/7/Summary")
			show: root.running
			writeAccessLevel: User.AccessUser
			onClicked: pageStack.push(root.qmlDir + "PageShellyMultiMeter.qml", { slotIndex: 7 })
		}

		MbSpinBox {
			description: "Abfrageintervall"
			show: root.running
			writeAccessLevel: User.AccessUser
			item {
				bind: Utils.path(root.svc, "/Settings/PollIntervalMs")
				unit: "ms"
				decimals: 0
				step: 250
				min: 250
				max: 10000
			}
		}
	}
}
