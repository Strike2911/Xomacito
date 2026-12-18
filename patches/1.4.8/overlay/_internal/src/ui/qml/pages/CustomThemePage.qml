import QtQuick
import QtQuick.Window
import "../wallpaper"
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

ScrollView {
    id: page
    property bool advanced: false
    readonly property bool dark: lum(theme.colors.text) > 0.5
    readonly property bool cleanBackground: true
    readonly property bool hasImage: Boolean(theme.backgroundImage) && String(theme.backgroundImage).length > 0

    readonly property var previews: ({"HatsuneDude":{"bg":["#e2ddcc","#10191d"],"surface":["#f7f6ee","#172327"],"primary":["#16766f","#47c8c0"],"accent":["#b51361","#ff629d"]},"Strike":{"bg":["#E8E9EC","#0D0D0F"],"surface":["#F5F5F6","#18191D"],"primary":["#4E607D","#63718D"],"accent":["#6D7D70","#87978A"]},"coffee_noir":{"bg":["#F3EDE9","#211612"],"surface":["#A77F72","#3E271F"],"primary":["#87503F","#C8795F"],"accent":["#A85838","#D89B54"]},"dorado":{"bg":["#F3EFE3","#1C190F"],"surface":["#A28E43","#362E12"],"primary":["#806500","#B29123"],"accent":["#416A63","#579486"]},"forest_moss":{"bg":["#EBF0E7","#131A0F"],"surface":["#77926B","#202E1A"],"primary":["#466B36","#5F8E4C"],"accent":["#7C5D22","#9B7A35"]},"green":{"bg":["#E5F0EB","#081A12"],"surface":["#4A9D7E","#0B2D1F"],"primary":["#087A50","#17865B"],"accent":["#1976A8","#247DA8"]},"midnight_ocean":{"bg":["#EDF5F8","#020A12"],"surface":["#DDF0F4","#061622"],"primary":["#007F92","#12D9ED"],"accent":["#6FAE16","#9DEB4F"]},"pink_diamond":{"bg":["#FAEBF1","#230F19"],"surface":["#BE668D","#3C1728"],"primary":["#A52D62","#B43D6D"],"accent":["#7442A1","#8454AD"]},"platinum_duality":{"bg":["#E9EBF3","#0A0C13"],"surface":["#F0F1F6","#11131B"],"primary":["#5265B8","#6677CA"],"accent":["#7659B7","#8A67D4"]},"red":{"bg":["#F7EBEB","#200E0F"],"surface":["#BE6469","#3B1517"],"primary":["#A62B32","#B9363E"],"accent":["#925126","#9C612E"]},"shrek":{"bg":["#EFF0E1","#171B09"],"surface":["#88964D","#272F0B"],"primary":["#5D700E","#718D13"],"accent":["#815719","#996A25"]},"sunset_lavender":{"bg":["#F1EDF8","#191325"],"surface":["#947CC7","#2A1E3E"],"primary":["#6D4CB3","#7955B7"],"accent":["#A94470","#AD4E78"]},"tokyo":{"bg":["#EAEDF6","#191D2C"],"surface":["#6F8FC7","#212B43"],"primary":["#3B67B3","#496FAF"],"accent":["#70479A","#7955A8"]},"aurora":{"bg":["#F5F5F4","#000000"],"surface":["#FFFFFF","#111111"],"primary":["#0A0A0A","#FFFFFF"],"accent":["#5B5BD6","#B9B4FF"]}})

    function preview(name) {
        var p = previews[name] || previews[String(name).toLowerCase()]
        var i = dark ? 1 : 0
        if (!p) return { bg: dark ? "#141414" : "#F2F2F2", surface: dark ? "#1E1E1E" : "#FFFFFF", primary: dark ? "#BDBDBD" : "#444444", accent: dark ? "#888888" : "#777777" }
        return { bg: p.bg[i], surface: p.surface[i], primary: p.primary[i], accent: p.accent[i] }
    }
    function label(name) {
        var special = { "aurora": "Aurora", "HatsuneDude": "Hatsune", "Strike": "Strike", "platinum_duality": "Platinum" }
        if (special[name]) return special[name]
        return String(name).replace(/_/g, " ").replace(/\b\w/g, function(c) { return c.toUpperCase() })
    }
    function lum(c) { var q = Qt.color(c); return 0.2126 * q.r + 0.7152 * q.g + 0.0722 * q.b }

    function selectPalette(name) {
        // El setTheme() de Python también borra el fondo; se vuelve a poner con su API pública.
        if (name === theme.themeName) return
        var imageUrl = theme.backgroundImage.toString()
        var imageOpacity = theme.backgroundOpacity
        settingsController.setValue("theme", name)
        if (imageUrl) {
            var path = imageUrl.indexOf("file:///") === 0 ? imageUrl.substring(8)
                     : imageUrl.indexOf("file://") === 0 ? imageUrl.substring(5) : imageUrl
            theme.setWallpaper(decodeURIComponent(path))
            theme.setWallpaperOpacity(imageOpacity)
        } else {
            theme.removeWallpaper()
        }
    }

    objectName: "personalizationPage"
    contentWidth: availableWidth
    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
    clip: true
    ScrollBar.vertical: XScrollBar {}

    component Caption: Text { color: theme.colors.textMuted; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true }
    component CardTitle: Text { color: theme.colors.text; font.pixelSize: 15; font.weight: Font.DemiBold }
    component Segment: Rectangle {
        id: seg
        property string text: ""
        property bool selected: false
        signal clicked()
        implicitWidth: segLabel.implicitWidth + 28; implicitHeight: 32; radius: 10
        color: selected ? theme.colors.primary : segArea.containsMouse ? theme.colors.surfaceRaised : "transparent"
        Behavior on color { ColorAnimation { duration: 140 } }
        Text { id: segLabel; anchors.centerIn: parent; text: seg.text; font.pixelSize: 12; font.weight: Font.DemiBold; color: seg.selected ? theme.colors.onPrimary : theme.colors.textMuted }
        MouseArea { id: segArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: seg.clicked() }
    }

    ColumnLayout {
        width: Math.max(0, page.availableWidth - 12)
        spacing: 16

        // ---------- Cabecera ----------
        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            Text { text: page.advanced ? "Personalización avanzada" : "Temas y fondo"; color: theme.colors.text; font.pixelSize: 22; font.weight: Font.DemiBold }
            Caption { text: "Elige una paleta, ponle una imagen y Xomacito toma sus colores. Todo se guarda solo." }
        }

        // ---------- Mis temas custom (avanzado) ----------
        XCard {
            visible: page.advanced
            Layout.fillWidth: true; implicitHeight: savedThemesContent.implicitHeight + 40
            ColumnLayout {
                id: savedThemesContent; anchors.fill: parent; anchors.margins: 20; spacing: 12
                CardTitle { text: "Mis temas" }
                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    XTextField { id: customName; objectName: "customThemeName"; Layout.fillWidth: true; placeholderText: "Nombre del tema"; maximumLength: 80 }
                    XButton { objectName: "saveCustomTheme"; text: "Guardar tema actual"; onClicked: theme.saveCustomTheme(customName.text) }
                }
                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    XComboBox { id: savedThemes; objectName: "savedCustomThemes"; Layout.fillWidth: true; model: theme.customThemes }
                    XButton { text: "Aplicar"; kind: "secondary"; enabled: savedThemes.currentIndex >= 0; onClicked: theme.applyCustomTheme(savedThemes.currentText) }
                    XButton { text: "Eliminar"; kind: "ghost"; enabled: savedThemes.currentIndex >= 0; onClicked: theme.deleteCustomTheme(savedThemes.currentText) }
                }
                Caption { text: theme.customizationStatus; visible: text.length > 0 }
            }
        }

        // ---------- Paleta ----------
        XCard {
            Layout.fillWidth: true; implicitHeight: paletteContent.implicitHeight + 40
            ColumnLayout {
                id: paletteContent; anchors.fill: parent; anchors.margins: 20; spacing: 16
                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        spacing: 2; Layout.fillWidth: true
                        CardTitle { text: "Paleta" }
                        Caption { text: "Cada tema pinta todo Xomacito con sus propios colores. Aurora es la estética original: negro limpio y blanco." }
                    }
                    Rectangle {
                        objectName: "appearanceSelector"
                        implicitWidth: appearanceRow.implicitWidth + 8; implicitHeight: 40; radius: 12
                        color: theme.colors.surfaceSoft; border.width: 1; border.color: theme.colors.border
                        Row {
                            id: appearanceRow; anchors.centerIn: parent; spacing: 2
                            Repeater {
                                model: [{v: "Dark", t: "Oscuro"}, {v: "Light", t: "Claro"}, {v: "System", t: "Sistema"}]
                                Segment {
                                    required property var modelData
                                    text: modelData.t
                                    selected: theme.appearance === modelData.v
                                    onClicked: theme.setAppearance(modelData.v)
                                }
                            }
                        }
                    }
                }

                Flow {
                    objectName: "themeCombo"
                    Layout.fillWidth: true
                    spacing: 12
                    Repeater {
                        model: theme.availableThemes
                        delegate: Item {
                            id: tileRoot
                            required property string modelData
                            readonly property var pv: page.preview(modelData)
                            readonly property bool current: modelData === theme.themeName
                            readonly property color ink: page.lum(pv.bg) > 0.5 ? "#141414" : "#F2F2F2"
                            width: 164; height: 116
                            Rectangle {
                                anchors.fill: parent
                                radius: 16
                                color: tileRoot.pv.bg
                                border.width: tileRoot.current ? 2 : 1
                                border.color: tileRoot.current ? theme.colors.primary : tileArea.containsMouse ? theme.colors.borderStrong : theme.colors.border
                                scale: tileArea.pressed ? 0.97 : tileArea.containsMouse ? 1.025 : 1
                                Behavior on scale { NumberAnimation { duration: settingsController.state.animationsEnabled ? 140 : 0; easing.type: Easing.OutCubic } }
                                Behavior on border.color { ColorAnimation { duration: 140 } }
                                clip: true
                                // mini ventana
                                Rectangle {
                                    x: 10; y: 10; width: parent.width - 20; height: 20; radius: 7; color: tileRoot.pv.surface
                                    Row {
                                        anchors.verticalCenter: parent.verticalCenter; x: 6; spacing: 5
                                        Rectangle { width: 26; height: 9; radius: 4.5; color: tileRoot.pv.primary }
                                        Rectangle { width: 16; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(tileRoot.ink, 0.28) }
                                        Rectangle { width: 16; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(tileRoot.ink, 0.28) }
                                    }
                                }
                                Rectangle { x: 10; y: 36; width: (parent.width - 26) * 0.62; height: 34; radius: 7; color: tileRoot.pv.surface
                                    Rectangle { x: 7; y: 8; width: parent.width * 0.55; height: 5; radius: 2.5; color: Qt.alpha(tileRoot.ink, 0.55) }
                                    Rectangle { x: 7; y: 18; width: parent.width * 0.38; height: 5; radius: 2.5; color: Qt.alpha(tileRoot.ink, 0.25) }
                                }
                                Rectangle { x: 16 + (parent.width - 26) * 0.62; y: 36; width: parent.width - x - 10; height: 34; radius: 7; color: tileRoot.pv.surface
                                    Rectangle { anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: tileRoot.pv.accent }
                                }
                                Text {
                                    x: 12; anchors.bottom: parent.bottom; anchors.bottomMargin: 10
                                    text: page.label(tileRoot.modelData); color: tileRoot.ink
                                    font.pixelSize: 12; font.weight: Font.DemiBold
                                }
                                Rectangle {
                                    visible: tileRoot.current
                                    anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 9
                                    width: 20; height: 20; radius: 10; color: theme.colors.primary
                                    Text { anchors.centerIn: parent; text: "✓"; color: theme.colors.onPrimary; font.pixelSize: 11; font.weight: Font.Bold }
                                }
                            }
                            MouseArea {
                                id: tileArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: page.selectPalette(tileRoot.modelData)
                            }
                            Accessible.role: Accessible.Button
                            Accessible.name: "Tema " + page.label(modelData)
                        }
                    }
                }

                RowLayout {
                    visible: !page.advanced && theme.customThemes.length > 0
                    Layout.fillWidth: true; spacing: 8
                    XComboBox { id: normalSavedThemes; Layout.fillWidth: true; model: theme.customThemes }
                    XButton { text: "Aplicar mi tema"; kind: "secondary"; enabled: normalSavedThemes.currentIndex >= 0; onClicked: theme.applyCustomTheme(normalSavedThemes.currentText) }
                }

                GridLayout {
                    objectName: "advancedCustomColors"
                    visible: page.advanced
                    Layout.fillWidth: true; columns: page.width > 1000 ? 4 : 3; columnSpacing: 10; rowSpacing: 10
                    Repeater {
                        model: [{key:"primary",label:"Principal"},{key:"accent",label:"Acento"},{key:"background",label:"Fondo"},{key:"surface",label:"Paneles"},{key:"surfaceRaised",label:"Controles"},{key:"text",label:"Texto"},{key:"textMuted",label:"Texto secundario"},{key:"border",label:"Bordes"}]
                        delegate: XButton {
                            required property var modelData
                            Layout.fillWidth: true; implicitHeight: 46; text: "     " + modelData.label; kind: "secondary"
                            onClicked: theme.chooseColor(modelData.key)
                            Rectangle { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 8; color: theme.colors[parent.modelData.key]; border.width: 1; border.color: theme.colors.borderStrong }
                        }
                    }
                }
                RowLayout {
                    visible: page.advanced; spacing: 8
                    XButton { text: "Restablecer colores"; kind: "ghost"; onClicked: { WallpaperLayout.tintApplied = false; theme.resetCustomization() } }
                    XButton { objectName: "restoreThemeDefaults"; text: "Restaurar tema original"; kind: "secondary"; onClicked: theme.restoreThemeDefaults() }
                }
            }
        }

        // ---------- Fondo ----------
        XCard {
            Layout.fillWidth: true; implicitHeight: backgroundContent.implicitHeight + 40
            ColumnLayout {
                id: backgroundContent; anchors.fill: parent; anchors.margins: 20; spacing: 16
                ColumnLayout {
                    spacing: 2; Layout.fillWidth: true
                    CardTitle { text: "Fondo" }
                    Caption { text: page.hasImage ? "Arrastra la imagen en la vista previa para encuadrarla." : "Elige una imagen y el tema tomará sus colores." }
                }
                GridLayout {
                    Layout.fillWidth: true
                    columns: page.width >= 1000 ? 2 : 1
                    columnSpacing: 24; rowSpacing: 16
                    Rectangle {
                        id: previewArea
                        Layout.fillWidth: true
                        Layout.preferredWidth: 650
                        Layout.preferredHeight: page.width >= 1000 ? 320 : 240
                        color: theme.colors.backgroundAlt
                        radius: 14; clip: true
                        border.width: 1; border.color: theme.colors.border
                        Item {
                            id: viewport
                            readonly property real aspect: page.Window.window ? page.Window.window.width / page.Window.window.height : 16 / 9
                            width: Math.min(parent.width - 2, (parent.height - 2) * aspect)
                            height: width / aspect
                            anchors.centerIn: parent
                            clip: true
                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient { orientation: Gradient.Horizontal
                                    GradientStop { position: 0; color: (page.hasImage || page.cleanBackground) ? theme.colors.background : theme.gradientColors[0] }
                                    GradientStop { position: 1; color: (page.hasImage || page.cleanBackground) ? theme.colors.backgroundAlt : theme.gradientColors[2] } }
                            }
                            WallpaperImage {
                                objectName: "wallpaperPreview"
                                anchors.fill: parent; source: theme.backgroundImage
                                imageOpacity: theme.backgroundOpacity; interactive: true
                            }
                            // mini Xomacito encima, con los colores actuales
                            Rectangle {
                                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 12
                                height: 28; radius: 9; color: Qt.alpha(theme.colors.surface, 0.92); border.width: 1; border.color: theme.colors.border
                                Row {
                                    anchors.verticalCenter: parent.verticalCenter; x: 10; spacing: 8
                                    Text { text: "XOMACITO"; color: theme.colors.text; font.pixelSize: 10; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
                                    Rectangle { width: 52; height: 16; radius: 6; color: theme.colors.primary; anchors.verticalCenter: parent.verticalCenter
                                        Text { anchors.centerIn: parent; text: "Descargar"; color: theme.colors.onPrimary; font.pixelSize: 8; font.weight: Font.DemiBold } }
                                    Text { text: "Cola"; color: theme.colors.textMuted; font.pixelSize: 9; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "Biblioteca"; color: theme.colors.textMuted; font.pixelSize: 9; anchors.verticalCenter: parent.verticalCenter }
                                }
                            }
                            Rectangle {
                                anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 12
                                width: Math.min(parent.width * 0.5, 220); height: 54; radius: 10
                                color: Qt.alpha(theme.colors.surface, 0.92); border.width: 1; border.color: theme.colors.border
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter; x: 10; spacing: 6
                                    Rectangle { width: 120; height: 6; radius: 3; color: Qt.alpha(theme.colors.text, 0.8) }
                                    Rectangle { width: 80; height: 6; radius: 3; color: Qt.alpha(theme.colors.text, 0.35) }
                                    Rectangle { width: 150; height: 4; radius: 2; color: theme.colors.surfaceRaised
                                        Rectangle { width: parent.width * 0.62; height: parent.height; radius: 2; color: theme.colors.accent } }
                                }
                            }
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; Layout.preferredWidth: 330
                        spacing: 14
                        RowLayout {
                            spacing: 8
                            XButton {
                                objectName: "chooseWallpaperButton"; text: page.hasImage ? "Cambiar imagen…" : "Elegir imagen…"; compact: true
                                onClicked: {
                                    var previous = theme.backgroundImage.toString()
                                    theme.chooseWallpaper()
                                    if (theme.backgroundImage.toString() !== previous && theme.backgroundImage) {
                                        theme.setWallpaperOpacity(0.5)
                                        WallpaperLayout.reset()
                                    }
                                }
                            }
                            XButton { text: "Quitar imagen"; compact: true; kind: "secondary"; visible: page.hasImage; onClicked: theme.removeWallpaper() }
                            XButton { text: "Otro degradado"; compact: true; kind: "ghost"; visible: !page.hasImage && !page.cleanBackground; onClicked: theme.randomizeGradient() }
                        }

                        // adaptar colores
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: adaptCol.implicitHeight + 24
                            radius: 12; color: theme.colors.surfaceSoft; border.width: 1; border.color: theme.colors.border
                            ColumnLayout {
                                id: adaptCol
                                anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                                anchors.margins: 12; spacing: 10
                                XSwitch {
                                    objectName: "adaptColorsSwitch"
                                    Layout.fillWidth: true
                                    text: "Adaptar los colores a la imagen"
                                    checked: WallpaperLayout.adaptColors
                                    onToggled: WallpaperLayout.adaptColors = checked
                                }
                                RowLayout {
                                    visible: page.hasImage && WallpaperLayout.adaptColors && WallpaperLayout.tintSwatches.length > 0
                                    Layout.fillWidth: true; spacing: 6
                                    Repeater {
                                        model: WallpaperLayout.tintSwatches.length > 0 ? WallpaperLayout.tintSwatches.split(",") : []
                                        Rectangle {
                                            required property string modelData
                                            width: 22; height: 22; radius: 11; color: modelData
                                            border.width: 1; border.color: Qt.alpha(theme.colors.text, 0.18)
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                    XButton { text: "Volver a leer"; compact: true; kind: "ghost"; onClicked: WallpaperLayout.tintKey = "" }
                                }
                                Caption {
                                    font.pixelSize: 11
                                    text: !page.hasImage ? "Cuando pongas una imagen, los botones, acentos y paneles tomarán sus tonos."
                                          : WallpaperLayout.adaptColors ? "Los botones, acentos y paneles usan los tonos de tu imagen."
                                          : "Se usan los colores originales del tema."
                                }
                            }
                        }

                        RowLayout {
                            visible: page.hasImage; spacing: 0
                            Rectangle {
                                implicitWidth: fitRow.implicitWidth + 8; implicitHeight: 40; radius: 12
                                color: theme.colors.surfaceSoft; border.width: 1; border.color: theme.colors.border
                                Row {
                                    id: fitRow; anchors.centerIn: parent; spacing: 2
                                    Segment { text: "Rellenar"; selected: WallpaperLayout.fit === "cover"; onClicked: WallpaperLayout.fit = "cover" }
                                    Segment { text: "Imagen completa"; selected: WallpaperLayout.fit === "contain"; onClicked: WallpaperLayout.fit = "contain" }
                                }
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true; enabled: page.hasImage; opacity: enabled ? 1 : 0.45
                            columns: 3; columnSpacing: 12; rowSpacing: 8
                            Text { text: "Opacidad"; color: theme.colors.textMuted; font.pixelSize: 12; Layout.preferredWidth: 72 }
                            XSlider { objectName: "wallpaperOpacitySlider"; Layout.fillWidth: true; from: 0; to: 1; value: theme.backgroundOpacity; onMoved: theme.setWallpaperOpacity(value); Accessible.name: "Opacidad de la imagen" }
                            Text { text: Math.round(theme.backgroundOpacity * 100) + "%"; color: theme.colors.text; font.pixelSize: 12; Layout.preferredWidth: 40; horizontalAlignment: Text.AlignRight }
                            Text { text: "Zoom"; color: theme.colors.textMuted; font.pixelSize: 12 }
                            XSlider { objectName: "wallpaperZoomSlider"; Layout.fillWidth: true; from: 1; to: 3; value: WallpaperLayout.zoom; onMoved: WallpaperLayout.zoom = value; Accessible.name: "Zoom del fondo" }
                            Text { text: Math.round(WallpaperLayout.zoom * 100) + "%"; color: theme.colors.text; font.pixelSize: 12; Layout.preferredWidth: 40; horizontalAlignment: Text.AlignRight }
                            Text { text: "Horizontal"; color: theme.colors.textMuted; font.pixelSize: 12 }
                            XSlider { objectName: "wallpaperPositionX"; Layout.fillWidth: true; from: 0; to: 1; value: WallpaperLayout.positionX; onMoved: WallpaperLayout.positionX = value; Accessible.name: "Posición horizontal del fondo" }
                            Item { width: 1 }
                            Text { text: "Vertical"; color: theme.colors.textMuted; font.pixelSize: 12 }
                            XSlider { objectName: "wallpaperPositionY"; Layout.fillWidth: true; from: 0; to: 1; value: WallpaperLayout.positionY; onMoved: WallpaperLayout.positionY = value; Accessible.name: "Posición vertical del fondo" }
                            Item { width: 1 }
                        }
                        XButton { text: "Restablecer encuadre"; compact: true; kind: "ghost"; visible: page.hasImage; onClicked: WallpaperLayout.reset() }
                    }
                }
                Caption { font.pixelSize: 11; color: theme.colors.textDim; text: "Tu imagen y su encuadre se conservan al cambiar de tema. Las imágenes nuevas empiezan al 50 % de opacidad." }
            }
        }
    }
}
