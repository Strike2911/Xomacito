import QtQuick
import QtQuick.Controls

Slider {
    id: control
    implicitHeight: 24
    leftPadding: 7
    rightPadding: 7
    background: Rectangle {
        x: control.leftPadding; y: (control.height - height) / 2
        width: control.availableWidth; height: 4; radius: 2; color: theme.colors.surfaceRaised
        Rectangle { width: control.visualPosition * parent.width; height: parent.height; radius: 2; color: theme.colors.primary }
    }
    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: (control.height - height) / 2
        width: control.pressed ? 16 : 14; height: width; radius: width / 2
        color: theme.colors.primary
        border.width: 3; border.color: theme.colors.background
        Behavior on width { NumberAnimation { duration: 90 } }
        Behavior on color { ColorAnimation { duration: 100 } }
    }
}
