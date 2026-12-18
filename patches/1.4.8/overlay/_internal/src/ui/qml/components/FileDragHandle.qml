import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    property var paths: []
    property string label: "Arrastrar archivos"
    implicitWidth: 150
    implicitHeight: 32
    radius: 8
    color: mouse.containsMouse ? theme.colors.surfaceRaised : theme.colors.surfaceSoft
    border.color: theme.colors.border
    opacity: enabled ? 1 : 0.4
    enabled: paths.length > 0
    Accessible.role: Accessible.Button
    Accessible.name: label
    Text { anchors.centerIn: parent; text: "↗  " + root.label; color: theme.colors.text; font.pixelSize: 11 }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.OpenHandCursor
        property point pressedAt
        property bool started: false
        onPressed: function(event) { pressedAt = Qt.point(event.x, event.y); started = false }
        onPositionChanged: function(event) {
            if (pressed && !started && Math.abs(event.x - pressedAt.x) + Math.abs(event.y - pressedAt.y) >= Qt.styleHints.startDragDistance) {
                started = true
                transferController.startDrag(root.paths)
            }
        }
    }
    ToolTip.visible: mouse.containsMouse
    ToolTip.text: "Arrastra a una carpeta u otra aplicación"
}
