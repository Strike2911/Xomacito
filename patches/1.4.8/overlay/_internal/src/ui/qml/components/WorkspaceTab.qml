import QtQuick
import QtQuick.Controls

Button {
    id: root
    property bool selected: false
    implicitHeight: 36
    implicitWidth: label.implicitWidth + 28
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.PageTab
    Accessible.selected: selected
    contentItem: Text {
        id: label
        text: root.text
        font.pixelSize: 12
        font.weight: root.selected ? Font.DemiBold : Font.Normal
        color: root.selected ? theme.colors.onPrimary : root.hovered ? theme.colors.text : theme.colors.textMuted
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    background: Rectangle {
        radius: 12
        color: root.selected ? theme.colors.primary : root.hovered ? theme.colors.surfaceRaised : "transparent"
        Behavior on color { ColorAnimation { duration: settingsController.state.animationsEnabled ? 140 : 0 } }
        border.width: root.activeFocus ? 1 : 0
        border.color: theme.colors.primary
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 24; height: 2; radius: 1
            color: theme.colors.primary
            visible: false
        }
    }
}
