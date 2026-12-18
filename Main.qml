import QtQuick
import QtQuick.Controls
import QtQuick.Window

QtObject {
    id: root
    property bool showMenu: false
    property bool showSystem: true
    property bool showMonitor: true
    property bool showApps: false
    property bool showLucy: false
    property string notice: "SNDE desktop session"
    readonly property color accent: "#28f29a"
    readonly property color cyan: "#38dbe8"
    readonly property color ink: "#071116"
    readonly property color panelColor: "#ed0b171e"
    readonly property color lineColor: "#38515b"
    readonly property color textColor: "#e8f1f4"
    readonly property color muted: "#9aafb8"

    component LabelText: Text {
        color: root.textColor
        font.pixelSize: 14
        renderType: Text.NativeRendering
    }

    component HeaderText: LabelText {
        font.pixelSize: 19
        font.bold: true
    }

    component GlassPanel: Rectangle {
        color: root.panelColor
        radius: 12
        border.color: root.lineColor
        border.width: 1
    }

    component ActionButton: Rectangle {
        id: button
        property string caption: ""
        property bool emphasized: false
        signal activated()
        implicitWidth: 112
        implicitHeight: 38
        radius: 7
        color: hit.containsMouse ? "#194936" : (emphasized ? "#0b593e" : "#12232b")
        border.color: hit.containsMouse || emphasized ? root.accent : "#2a414b"

        LabelText {
            anchors.centerIn: parent
            text: button.caption
            font.pixelSize: 13
            font.bold: button.emphasized
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            onClicked: button.activated()
        }
    }

    component Meter: Item {
        id: meter
        property string label: ""
        property string reading: ""
        property real value: 0
        property color tint: root.accent
        width: 354
        height: 54

        LabelText { text: meter.label; font.bold: true }
        LabelText { anchors.right: parent.right; text: meter.reading; font.pixelSize: 13 }
        Rectangle {
            y: 29
            width: parent.width
            height: 8
            radius: 4
            color: "#20333b"
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, meter.value / 100))
                height: parent.height
                radius: 4
                color: meter.tint
            }
        }
    }

    Window {
        id: desktop
        objectName: "snde-desktop"
        visible: true
        title: "SNDE Desktop"
        color: root.ink
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnBottomHint
        visibility: Window.FullScreen
        Image {
            anchors.fill: parent
            source: "qrc:/assets/wallpaper.png"
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
        }
        Rectangle { anchors.fill: parent; color: "#32040b0e" }
        Column {
            anchors.centerIn: parent
            spacing: 5
            LabelText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "SNAKE NEXUS"
                font.pixelSize: Math.max(30, Math.min(62, desktop.width / 25))
                font.bold: true
                font.letterSpacing: 8
                color: "#e8f4f1"
            }
            LabelText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "S N D E   •   DESKTOP ENVIRONMENT"
                font.pixelSize: 16
                font.letterSpacing: 4
                color: root.accent
            }
        }
    }

    Window {
        id: topBar
        x: 0; y: 0
        width: Screen.width; height: 50
        visible: true
        color: "#f5071117"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#344b55" }

        ActionButton {
            x: 8; y: 6; width: 126; height: 38
            caption: "S  SNDE"
            emphasized: true
            onActivated: root.showMenu = !root.showMenu
        }
        LabelText {
            x: 148; anchors.verticalCenter: parent.verticalCenter
            text: "Snake Nexus Desktop Environment"
            color: root.muted
            font.pixelSize: 13
        }
        Row {
            x: 470; anchors.verticalCenter: parent.verticalCenter; spacing: 5
            Repeater {
                model: [1, 2, 3, 4]
                delegate: ActionButton {
                    required property int modelData
                    width: 31; height: 30
                    caption: String(modelData)
                    emphasized: modelData === 1
                    onActivated: systemInfo.switchWorkspace(modelData - 1)
                }
            }
        }
        LabelText { x: 625; anchors.verticalCenter: parent.verticalCenter; text: "CPU  " + systemInfo.cpu.toFixed(0) + "%"; color: root.accent; font.bold: true }
        LabelText { x: 735; anchors.verticalCenter: parent.verticalCenter; text: "RAM  " + systemInfo.memoryText; font.pixelSize: 13 }
        LabelText { x: 1030; anchors.verticalCenter: parent.verticalCenter; text: systemInfo.network; color: root.cyan; font.pixelSize: 12 }
        LabelText { anchors.right: clockMenu.left; anchors.rightMargin: 15; anchors.verticalCenter: parent.verticalCenter; text: "●  " + systemInfo.lucyStatus; color: systemInfo.lucyAvailable ? root.accent : root.muted; font.pixelSize: 12 }
        ActionButton {
            id: clockMenu
            anchors.right: powerButton.left; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
            width: 155; height: 34
            caption: systemInfo.clock
            onActivated: root.notice = "System time: " + systemInfo.clock
        }
        ActionButton {
            id: powerButton
            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
            width: 36; height: 34; caption: "⏻"
            onActivated: root.showMenu = !root.showMenu
        }
    }

    Window {
        id: dock
        x: 9; y: 77
        width: 80; height: Math.max(450, Screen.height - 124)
        visible: true
        color: "#ef09151b"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        GlassPanel { anchors.fill: parent; color: "#e909151b"; border.color: "#246e55" }
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 10; spacing: 5
            Repeater {
                model: [
                    { name: "Terminal", icon: ">_" },
                    { name: "Files", icon: "DIR" },
                    { name: "Firefox", icon: "WEB" },
                    { name: "Settings", icon: "SET" },
                    { name: "Applications", icon: "APP" },
                    { name: "Lucy", icon: "L" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    width: 66; height: 66; radius: 8
                    color: itemMouse.containsMouse ? "#194936" : "transparent"
                    LabelText {
                        anchors.horizontalCenter: parent.horizontalCenter; y: 7
                        text: modelData.icon; color: root.accent; font.bold: true; font.pixelSize: 18
                    }
                    LabelText {
                        anchors.horizontalCenter: parent.horizontalCenter; y: 40
                        text: modelData.name; font.pixelSize: 10
                    }
                    MouseArea {
                        id: itemMouse; anchors.fill: parent; hoverEnabled: true
                        onClicked: {
                            if (modelData.name === "Applications") root.showApps = !root.showApps
                            else if (modelData.name === "Lucy") root.showLucy = true
                            else systemInfo.launch(modelData.name)
                        }
                    }
                }
            }
        }
    }

    Window {
        id: appMenu
        x: 97; y: Math.max(58, Screen.height - 525)
        width: 300; height: 460
        visible: root.showMenu
        color: "#f20a171d"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        GlassPanel { anchors.fill: parent; color: "#f20a171d"; border.color: root.accent }
        HeaderText { x: 18; y: 17; text: "Snake Nexus"; color: root.accent }
        LabelText { x: 18; y: 47; text: "Applications and system tools"; color: root.muted; font.pixelSize: 12 }
        Column {
            x: 13; y: 82; spacing: 4
            Repeater {
                model: ["Terminal", "Files", "Firefox", "Settings", "Network Settings", "Applications", "System Monitor", "System Overview", "Lucy"]
                delegate: ActionButton {
                    required property string modelData
                    width: 272; height: 32; caption: modelData
                    onActivated: {
                        root.showMenu = false
                        if (modelData === "Applications") root.showApps = true
                        else if (modelData === "System Monitor") root.showMonitor = true
                        else if (modelData === "System Overview") root.showSystem = true
                        else if (modelData === "Lucy") root.showLucy = true
                        else systemInfo.launch(modelData)
                    }
                }
            }
        }
        ActionButton { x: 13; y: 420; width: 272; height: 32; caption: "End SNDE session"; onActivated: systemInfo.quitSession() }
    }

    Window {
        id: systemOverview
        x: Math.max(95, Math.min(250, (Screen.width - width) / 2 - 275)); y: 92
        width: 550; height: 350
        visible: root.showSystem
        title: "System Overview"
        color: root.ink
        minimumWidth: 460; minimumHeight: 300
        Column {
            anchors.fill: parent; anchors.margins: 22; spacing: 12
            HeaderText { text: "System Overview"; color: root.accent }
            LabelText { text: "SNAKE NEXUS DESKTOP"; color: root.muted; font.family: "monospace"; font.bold: true; font.pixelSize: 12 }
            Rectangle { width: parent.width; height: 1; color: root.lineColor }
            LabelText {
                width: parent.width
                text: "Desktop session: SNDE\nRunning kernel: " + systemInfo.kernel + "\nCPU load: " + systemInfo.cpu.toFixed(0) + "%\nMemory: " + systemInfo.memoryText + "\nNetwork: " + systemInfo.network
                font.family: "monospace"; font.pixelSize: 14; lineHeight: 1.5; wrapMode: Text.Wrap
            }
            Item { height: 8 }
            ActionButton { caption: "Open Terminal"; emphasized: true; onActivated: systemInfo.launch("Terminal") }
        }
    }

    Window {
        id: monitor
        x: Math.max(96, Screen.width - 430); y: 72
        width: 410; height: 218
        visible: root.showMonitor
        title: "System Monitor"
        color: root.ink
        Column {
            anchors.fill: parent; anchors.margins: 20; spacing: 10
            HeaderText { text: "System Monitor" }
            Meter { width: parent.width; label: "CPU"; reading: systemInfo.cpu.toFixed(0) + "%"; value: systemInfo.cpu }
            Meter { width: parent.width; label: "Memory"; reading: systemInfo.memoryText; value: systemInfo.memory; tint: root.cyan }
            LabelText { text: systemInfo.network; color: root.cyan; font.pixelSize: 12 }
        }
    }

    Window {
        id: applications
        x: Math.max(95, Math.min(270, (Screen.width - width) / 2 - 150)); y: Math.max(100, Screen.height - 430)
        width: 460; height: 350
        visible: root.showApps
        title: "Applications"
        color: root.ink
        Column {
            anchors.fill: parent; anchors.margins: 20; spacing: 10
            HeaderText { text: "Applications"; color: root.accent }
            LabelText { text: "Open applications installed on this system."; color: root.muted; font.pixelSize: 12 }
            Repeater {
                model: ["Terminal", "Files", "Firefox", "Settings", "Network Settings"]
                delegate: ActionButton {
                    required property string modelData
                    width: parent.width; caption: modelData
                    onActivated: systemInfo.launch(modelData)
                }
            }
            LabelText { text: "Software installation is managed by the host package service."; color: root.muted; font.pixelSize: 12; wrapMode: Text.WordWrap }
        }
    }

    Window {
        id: lucyWindow
        x: Math.max(96, Screen.width - 455); y: 305
        width: 430; height: 460
        visible: root.showLucy
        title: "Lucy Assistant"
        color: root.ink
        Column {
            anchors.fill: parent; anchors.margins: 20; spacing: 12
            HeaderText { text: "Lucy"; color: root.accent; font.pixelSize: 26 }
            LabelText { text: "Your Snake Nexus assistant"; color: root.muted }
            Rectangle { width: parent.width; height: 1; color: root.lineColor }
            LabelText {
                width: parent.width; wrapMode: Text.WordWrap
                text: systemInfo.lucyAvailable ? "Lucy is installed and ready to open in her own window." : "Lucy can be connected by setting SNDE_LUCY_COMMAND to her launcher."
                color: systemInfo.lucyAvailable ? root.accent : root.muted
            }
            ActionButton {
                width: parent.width; caption: systemInfo.lucyAvailable ? "Open Lucy" : "Check Lucy launcher"
                emphasized: true
                onActivated: {
                    if (systemInfo.lucyAvailable) systemInfo.launch("Lucy")
                    else root.notice = systemInfo.lucyStatus
                }
            }
            Item { height: 10 }
            HeaderText { text: "Today's Tasks"; font.pixelSize: 17 }
            LabelText { width: parent.width; wrapMode: Text.WordWrap; text: "Open Lucy from here. She runs as a separate application so her work can continue independently of the desktop shell."; color: root.muted }
            Item { height: 8 }
            LabelText { width: parent.width; wrapMode: Text.WordWrap; text: root.notice; color: root.muted; font.pixelSize: 12 }
        }
    }

    Window {
        id: statusBar
        x: 98; y: Screen.height - 40
        width: Math.max(400, Screen.width - 116); height: 30
        visible: true
        color: "#e507141a"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        LabelText { anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: root.notice; color: root.muted; font.pixelSize: 12 }
    }
}
