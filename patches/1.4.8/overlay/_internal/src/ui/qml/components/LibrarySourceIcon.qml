import QtQuick

Canvas {
    id: root
    property string kind: "folder"
    property color ink: theme.colors.primary
    implicitWidth: 22
    implicitHeight: 22
    Accessible.ignored: true
    onKindChanged: requestPaint()
    onInkChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        var c = getContext("2d")
        c.reset(); c.scale(width / 24, height / 24)
        c.strokeStyle = ink; c.fillStyle = ink; c.lineWidth = 1.8
        c.lineCap = "round"; c.lineJoin = "round"
        if (kind === "folder") {
            c.beginPath(); c.moveTo(3, 7); c.lineTo(3, 5); c.lineTo(10, 5); c.lineTo(12, 8); c.lineTo(21, 8); c.lineTo(21, 19); c.lineTo(3, 19); c.closePath(); c.stroke()
        } else if (kind === "grid") {
            for (var x = 4; x < 19; x += 10) for (var y = 4; y < 19; y += 10) c.strokeRect(x, y, 6, 6)
        } else if (kind === "web") {
            c.beginPath(); c.arc(12, 12, 9, 0, Math.PI * 2); c.stroke()
            c.beginPath(); c.moveTo(3, 12); c.lineTo(21, 12); c.moveTo(12, 3); c.bezierCurveTo(5, 9, 5, 15, 12, 21); c.bezierCurveTo(19, 15, 19, 9, 12, 3); c.stroke()
        } else if (kind === "download") {
            c.beginPath(); c.moveTo(12, 3); c.lineTo(12, 15); c.moveTo(7, 10); c.lineTo(12, 15); c.lineTo(17, 10); c.moveTo(4, 17); c.lineTo(4, 21); c.lineTo(20, 21); c.lineTo(20, 17); c.stroke()
        } else if (kind === "star") {
            c.beginPath()
            for (var i = 0; i < 10; i++) {
                var angle = -Math.PI / 2 + i * Math.PI / 5
                var radius = i % 2 ? 4.3 : 9
                var px = 12 + Math.cos(angle) * radius, py = 12 + Math.sin(angle) * radius
                if (i === 0) c.moveTo(px, py); else c.lineTo(px, py)
            }
            c.closePath(); c.stroke()
        } else if (kind === "clip") {
            c.strokeRect(3, 5, 18, 14)
            for (var k = 6; k <= 18; k += 6) { c.beginPath(); c.moveTo(k, 5); c.lineTo(k, 8); c.moveTo(k, 16); c.lineTo(k, 19); c.stroke() }
        } else {
            c.strokeRect(6, 7, 15, 14); c.beginPath(); c.moveTo(3, 17); c.lineTo(3, 3); c.lineTo(17, 3); c.stroke()
        }
    }
}
