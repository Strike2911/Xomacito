pragma Singleton
import QtCore

Settings {
    category: "WallpaperLayout"
    property real positionX: 0.5
    property real positionY: 0.5
    property real zoom: 1.0
    property string fit: "cover"
    // Aurora: los colores del tema se adaptan a la imagen de fondo
    property bool adaptColors: true
    property bool tintApplied: false
    property string tintKey: ""
    property string tintSwatches: ""
    function reset() {
        positionX = 0.5
        positionY = 0.5
        zoom = 1.0
        fit = "cover"
    }
}
