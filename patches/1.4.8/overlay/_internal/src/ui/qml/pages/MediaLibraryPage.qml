import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia
import QtQml.Models
import "../components"

ColumnLayout {
    id: page
    objectName: "mediaLibraryPage"
    property var viewState: mediaLibraryController.state
    property var selected: viewState.selected || ({})
    property bool hasMedia: Boolean(selected.path)
    property bool temporal: hasMedia && selected.kind !== "Imagen"
    property bool webMode: Boolean(viewState.webMode)
    property string playbackError: ""
    property string contextFolder: ""
    spacing: 10
    Connections {
        target: mediaLibraryController
        function onPremiereSetupRequested() { premiereSetup.open() }
    }
    Popup {
        id: premiereSetup; objectName: "premiereSetupPopup"
        parent: Overlay.overlay; anchors.centerIn: parent
        width: Math.min(620, parent.width - 32); height: Math.min(570, parent.height - 32)
        modal: true; focus: true; padding: 20
        background: Rectangle { color: theme.colors.surface; radius: 18; border.color: theme.colors.border }
        ScrollView {
            anchors.fill: parent; contentWidth: availableWidth; clip: true
            ColumnLayout {
                width: parent.width; spacing: 14
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Conectar con Premiere"; Layout.fillWidth: true; color: theme.colors.text; font.pixelSize: 20; font.bold: true }
                    XButton { text: "Cerrar"; compact: true; kind: "ghost"; onClicked: premiereSetup.close() }
                }
                Text { Layout.fillWidth: true; text: "1. Instalar Xomacito Link"; font.bold: true; color: theme.colors.text }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.colors.textMuted; text: "Requiere Premiere 25.6 o posterior y Creative Cloud Desktop. El panel viene incluido en Xomacito; Adobe debe instalarlo para que aparezca en Premiere." }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: page.viewState.premiereSetupBusy; visible: running; implicitHeight: 32 }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: page.viewState.premiereSetup.verified ? theme.colors.accent : theme.colors.text; text: page.viewState.premiereSetupBusy ? "Esperando respuesta del instalador de Adobe…" : page.viewState.premiereSetup.message || "Comprobando instalación…" }
                RowLayout {
                    Layout.fillWidth: true
                    XButton { Layout.fillWidth: true; text: page.viewState.premiereSetup.verified ? "Reinstalar panel" : "Instalar / actualizar"; compact: true; enabled: !page.viewState.premiereSetupBusy && Boolean(page.viewState.premiereSetup.canInstall); onClicked: mediaLibraryController.installPremierePanel() }
                    XButton { Layout.fillWidth: true; text: "Comprobar estado"; compact: true; kind: "secondary"; enabled: !page.viewState.premiereSetupBusy; onClicked: mediaLibraryController.checkPremiereSetup() }
                }
                Text { Layout.fillWidth: true; text: "2. Abrir el panel y vincular"; font.bold: true; color: theme.colors.text }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.colors.textMuted; text: "Reinicia Premiere y abre Ventana > Plugins UXP > Xomacito Link. En el panel, selecciona esta carpeta y abre un proyecto:" }
                Text { Layout.fillWidth: true; wrapMode: Text.WrapAnywhere; color: theme.colors.text; text: page.viewState.rootPath || "" }
                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: theme.colors.accent; text: premiereController.state.connected ? "Proyecto conectado a Xomacito." : "Esperando conexión del panel de Premiere." }
                RowLayout {
                    Layout.fillWidth: true
                    XButton { Layout.fillWidth: true; text: "Abrir CCX"; compact: true; kind: "ghost"; enabled: !page.viewState.premiereSetupBusy; onClicked: mediaLibraryController.openPremierePackage() }
                    XButton { Layout.fillWidth: true; text: "Ver archivo"; compact: true; kind: "ghost"; onClicked: mediaLibraryController.showPremierePackage() }
                    XButton { Layout.fillWidth: true; text: "Ayuda Adobe"; compact: true; kind: "ghost"; onClicked: Qt.openUrlExternally("https://developer.adobe.com/premiere-pro/uxp/plugins/distribution/install/") }
                }
            }
        }
    }
    onVisibleChanged: if (!visible) inspector.pause()


    function clock(ms) {
        var seconds = Math.floor(ms / 1000)
        return Math.floor(seconds / 60).toString().padStart(2, "0") + ":" + (seconds % 60).toString().padStart(2, "0")
    }

    Shortcut { sequence: "Ctrl+B"; enabled: page.visible; onActivated: mediaLibraryController.setPanelVisible("sources", !page.viewState.sourcesVisible) }
    Shortcut { sequence: "Ctrl+I"; enabled: page.visible; onActivated: mediaLibraryController.setPanelVisible("inspector", !page.viewState.inspectorVisible) }
    Shortcut { sequence: "Ctrl+Shift+F"; enabled: page.visible; onActivated: mediaLibraryController.toggleFocusMode() }
    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Text { text: "Biblioteca"; color: theme.colors.text; font.pixelSize: 20; font.weight: Font.DemiBold }
        Text { visible: page.width > 1100; text: page.viewState.itemCount + " archivos"; color: theme.colors.textMuted; font.pixelSize: 12 }
        Item { Layout.fillWidth: true }
        XButton { objectName: "libraryIndexFilters"; text: "Filtros"; compact: true; kind: "ghost"; onClicked: indexFilterMenu.open()
            Menu {
                id: indexFilterMenu
                MenuItem { objectName: "libraryHideAppleDouble"; text: "Ocultar archivos Mac (._)"; checkable: true; checked: page.viewState.hideAppleDouble; onTriggered: mediaLibraryController.setHideAppleDouble(checked) }
                MenuItem { text: "Excluir carpeta del índice…"; onTriggered: mediaLibraryController.chooseExcludedFolder() }
                Menu {
                    id: excludedMenu
                    title: "Carpetas excluidas (" + page.viewState.hiddenFolderCount + ")"
                    enabled: page.viewState.hiddenFolderCount > 0
                    Instantiator {
                        model: page.viewState.excludedFolders || []
                        delegate: MenuItem { text: "Mostrar: " + modelData; onTriggered: mediaLibraryController.setFolderExcluded(modelData, false) }
                        onObjectAdded: function(index, object) { excludedMenu.insertItem(index, object) }
                        onObjectRemoved: function(index, object) { excludedMenu.removeItem(object) }
                    }
                    MenuSeparator {}
                    MenuItem { text: "Mostrar todas"; onTriggered: mediaLibraryController.restoreHiddenFolders() }
                }
            }
            ToolTip.visible: hovered; ToolTip.text: "Filtrar archivos Mac y gestionar carpetas excluidas"
        }
        XButton { objectName: "libraryToggleSources"; text: "Carpetas"; compact: true; kind: page.viewState.sourcesVisible ? "secondary" : "ghost"; onClicked: mediaLibraryController.setPanelVisible("sources", !page.viewState.sourcesVisible); ToolTip.visible: hovered; ToolTip.text: "Mostrar / ocultar carpetas · Ctrl+B" }
        XButton { objectName: "libraryToggleInspector"; text: "Vista previa"; compact: true; kind: page.viewState.inspectorVisible ? "secondary" : "ghost"; onClicked: mediaLibraryController.setPanelVisible("inspector", !page.viewState.inspectorVisible); ToolTip.visible: hovered; ToolTip.text: "Mostrar / ocultar vista previa · Ctrl+I" }
        XButton { objectName: "libraryFocusButton"; text: page.viewState.focusMode ? "Restaurar paneles" : "Solo archivos"; compact: true; kind: page.viewState.focusMode ? "secondary" : "ghost"; onClicked: mediaLibraryController.toggleFocusMode(); ToolTip.visible: hovered; ToolTip.text: "Ampliar el contenido · Ctrl+Shift+F" }
        XButton { visible: !page.viewState.sourcesVisible; text: "+ Carpeta"; compact: true; kind: "ghost"; onClicked: mediaLibraryController.linkFolder() }
        XButton { text: premiereController.state.connected ? "Premiere conectado" : "Conectar Premiere"; compact: true; kind: "secondary"; onClicked: appController.setPage(3) }
        XButton { text: "Actualizar"; compact: true; kind: "ghost"; enabled: !page.viewState.busy; onClicked: mediaLibraryController.refresh() }
    }
    RowLayout {
        visible: page.viewState.busy
        Layout.fillWidth: true
        Text { text: page.viewState.status; color: theme.colors.textMuted; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
        ProgressBar { objectName: "libraryIndexProgress"; Layout.preferredWidth: 180; value: Math.max(0, page.viewState.progress); indeterminate: page.viewState.progress < 0 }
    }
    SplitView {
        id: panes; objectName: "mediaBrowserPanes"
        Layout.fillWidth: true; Layout.fillHeight: true; orientation: Qt.Horizontal
        handle: Rectangle {
            implicitWidth: 9; color: "transparent"
            Rectangle { width: 2; height: 32; radius: 1; anchors.centerIn: parent; color: SplitHandle.hovered || SplitHandle.pressed ? theme.colors.accent : theme.colors.border }
        }
        XCard {
            id: sourcesPanel
            objectName: "librarySourcesPanel"
            visible: page.viewState.sourcesVisible
            SplitView.preferredWidth: page.viewState.sourcesPanelWidth
            SplitView.minimumWidth: 220
            SplitView.maximumWidth: 520
            onWidthChanged: if (visible && width >= 220) sourcesWidthSave.restart()
            Timer { id: sourcesWidthSave; interval: 350; onTriggered: if (sourcesPanel.visible && sourcesPanel.width >= 220) mediaLibraryController.savePanelWidth("sources", sourcesPanel.width) }
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: function(eventPoint) {
                    var local = sourcesPanel.mapToItem(sources, eventPoint.position.x, eventPoint.position.y)
                    if (local.x >= 0 && local.x < sources.width && local.y >= 0 && local.y < sources.height
                            && sources.indexAt(local.x + sources.contentX, local.y + sources.contentY) >= 0) return
                    var point = sourcesPanel.mapToItem(page, eventPoint.position.x, eventPoint.position.y)
                    sourcesBlankMenu.popup(point.x, point.y)
                }
            }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 10
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Carpetas y colecciones"; Layout.fillWidth: true; elide: Text.ElideRight; color: theme.colors.text; font.pixelSize: 15; font.weight: Font.DemiBold }
                    XButton { text: "‹"; implicitWidth: 30; Layout.preferredWidth: 30; leftPadding: 5; rightPadding: 5; font.pixelSize: 20; compact: true; kind: "ghost"; Accessible.name: "Ocultar carpetas"; onClicked: mediaLibraryController.setPanelVisible("sources", false) }
                }
                XButton { Layout.fillWidth: true; text: "+  Indexar carpeta"; compact: true; kind: "secondary"; onClicked: mediaLibraryController.linkFolder() }
                ListView {
                    id: sources; objectName: "librarySources"; Layout.fillWidth: true; Layout.fillHeight: true
                    model: mediaLibraryController.sourceModel; clip: true; spacing: 2
                    ScrollBar.vertical: XScrollBar {}
                    delegate: Rectangle {
                        id: sourceRow
                        width: Math.max(0, sources.width - 12)
                        height: model.section ? 48 : 44
                        radius: 8
                        Accessible.role: Accessible.Button
                        Accessible.name: model.label + ", " + model.count + " archivos"
                        color: page.viewState.scope === model.key ? Qt.alpha(theme.colors.primary, 0.13) : sourceMouse.containsMouse ? theme.colors.surfaceRaised : "transparent"
                        MouseArea {
                            id: sourceMouse; anchors.fill: parent; hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: function(mouse) {
                                if (mouse.button === Qt.RightButton) {
                                    if (model.key.indexOf("folder:") !== 0) return
                                    page.contextFolder = model.key.substring(7)
                                    var point = mapToItem(page, mouse.x, mouse.y)
                                    folderContextMenu.popup(point.x, point.y)
                                } else mediaLibraryController.setScope(model.key)
                            }
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 6 + Math.min(model.depth, 8) * 14
                            anchors.rightMargin: 8
                            spacing: 9
                            Item {
                                Layout.preferredWidth: 16; Layout.preferredHeight: 30
                                Canvas {
                                    anchors.centerIn: parent; width: 14; height: 14; visible: model.branch
                                    property bool expanded: model.expanded
                                    property color ink: theme.colors.textMuted
                                    onExpandedChanged: requestPaint()
                                    onInkChanged: requestPaint()
                                    onPaint: {
                                        var c = getContext("2d"); c.reset(); c.strokeStyle = ink; c.lineWidth = 2; c.lineCap = "round"; c.lineJoin = "round"; c.beginPath()
                                        if (expanded) { c.moveTo(3, 5); c.lineTo(7, 9); c.lineTo(11, 5) }
                                        else { c.moveTo(5, 3); c.lineTo(9, 7); c.lineTo(5, 11) }
                                        c.stroke()
                                    }
                                }
                                MouseArea { anchors.fill: parent; enabled: model.branch; cursorShape: Qt.PointingHandCursor; onClicked: mediaLibraryController.toggleSource(model.key) }
                            }
                            LibrarySourceIcon { Layout.preferredWidth: 22; Layout.preferredHeight: 22; kind: model.icon || "folder"; ink: model.color || (model.section ? theme.colors.textMuted : theme.colors.primary) }
                            Text { Layout.fillWidth: true; text: model.label; elide: Text.ElideRight; color: page.viewState.scope === model.key ? theme.colors.primary : theme.colors.text; font.pixelSize: 14; font.weight: model.section ? Font.DemiBold : Font.Normal }
                            Text { visible: !model.section && model.key.indexOf("web:") !== 0; text: model.count; color: theme.colors.textMuted; font.pixelSize: 12; Layout.minimumWidth: 16; horizontalAlignment: Text.AlignRight }
                        }
                        ToolTip.visible: sourceMouse.containsMouse
                        ToolTip.delay: 500
                        ToolTip.text: model.tooltip || model.label
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    XButton { Layout.fillWidth: true; text: "+ Nueva colección"; compact: true; kind: "ghost"; onClicked: mediaLibraryController.createCollection() }
                    XButton {
                        text: "···"; implicitWidth: 36; Layout.preferredWidth: 36; compact: true; leftPadding: 5; rightPadding: 5; kind: "ghost"
                        Accessible.name: "Opciones de carpetas"
                        onClicked: folderMenu.open()
                        Menu {
                            id: folderMenu
                            MenuItem { text: "Quitar de biblioteca"; enabled: page.viewState.scope.indexOf("collection:") === 0 || (page.viewState.scope.indexOf("folder:") === 0 && page.viewState.scope !== "folder:" + page.viewState.rootPath); onTriggered: mediaLibraryController.removeSource() }
                            MenuItem { text: "Cambiar carpeta de descargas…"; enabled: !page.viewState.busy; onTriggered: mediaLibraryController.chooseLibraryFolder() }
                        }
                        ToolTip.visible: hovered
                        ToolTip.text: "Opciones de carpetas y colecciones"
                    }
                }
                Text { Layout.fillWidth: true; text: page.viewState.itemCount + " archivos indexados"; color: theme.colors.textMuted; font.pixelSize: 12 }

            }
        }
        XCard {
            objectName: "libraryContentPanel"
            SplitView.fillWidth: true; SplitView.minimumWidth: 280
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    Text { Layout.fillWidth: true; text: page.viewState.scopeTitle; elide: Text.ElideRight; color: theme.colors.text; font.pixelSize: 16; font.weight: Font.DemiBold }
                    XButton { text: page.viewState.viewMode === "grid" ? "Lista" : "Cuadrícula"; implicitWidth: 92; compact: true; kind: "ghost"; onClicked: mediaLibraryController.setBrowserValue("viewMode", page.viewState.viewMode === "grid" ? "list" : "grid"); ToolTip.visible: hovered; ToolTip.text: "Alternar lista / cuadrícula" }
                }
                XTextField { objectName: "librarySearch"; Layout.fillWidth: true; placeholderText: page.webMode ? "Buscar en " + page.viewState.webProvider + "…" : "Buscar medios…"; text: page.viewState.searchText; onTextEdited: mediaLibraryController.setSearchText(text); onAccepted: if (page.webMode) mediaLibraryController.searchWeb(1) }
                RowLayout {
                    visible: page.webMode; Layout.fillWidth: true; spacing: 5
                    XButton { Layout.fillWidth: true; text: page.viewState.webBusy ? "Buscando…" : "Buscar"; compact: true; enabled: !page.viewState.webBusy && !page.viewState.webNeedsKey; onClicked: mediaLibraryController.searchWeb(1) }
                    XButton { visible: ["Freesound", "Pixabay", "Pexels"].indexOf(page.viewState.webProvider) >= 0; text: "Clave API"; compact: true; kind: "secondary"; onClicked: mediaLibraryController.configureWebKey() }
                }
                RowLayout {
                    Layout.fillWidth: true; spacing: 4
                    XComboBox { Layout.fillWidth: true; compact: true; model: ["Todos", "Imagen", "Video", "Audio"]; currentIndex: model.indexOf(page.viewState.kindFilter); onActivated: mediaLibraryController.setBrowserValue("kindFilter", currentText) }
                    XComboBox { visible: !page.webMode; Layout.fillWidth: true; compact: true; model: ["Nombre", "Tamaño", "Duración", "Tipo"]; onActivated: mediaLibraryController.setBrowserValue("sortBy", ["name", "sizeBytes", "duration", "extension"][currentIndex]) }
                    XButton { visible: !page.webMode; text: page.viewState.sortDescending ? "↓" : "↑"; compact: true; implicitWidth: 32; leftPadding: 6; rightPadding: 6; kind: "ghost"; onClicked: mediaLibraryController.setBrowserValue("sortDescending", !page.viewState.sortDescending) }
                }
                RowLayout {
                    visible: page.viewState.viewMode === "list"; Layout.fillWidth: true
                    Text { text: "NOMBRE"; Layout.fillWidth: true; color: theme.colors.textMuted; font.pixelSize: 11 }
                    Text { text: "TIPO / TAMAÑO"; color: theme.colors.textMuted; font.pixelSize: 11 }
                }
                Item {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    GridView {
                        id: grid; objectName: "libraryGrid"; anchors.fill: parent; visible: page.viewState.viewMode === "grid"
                        clip: true; model: mediaLibraryController.browserModel
                        cellWidth: width / Math.max(1, Math.floor(width / page.viewState.tileSize)); cellHeight: cellWidth * 9 / 16 + 68
                        ScrollBar.vertical: XScrollBar {}
                        delegate: mediaDelegate
                        Keys.onPressed: function(event) { if (event.key === Qt.Key_A && event.modifiers & Qt.ControlModifier) { mediaLibraryController.selectAllVisible(); event.accepted = true } }
                    }
                    ListView {
                        id: list; objectName: "libraryFiles"; anchors.fill: parent; visible: page.viewState.viewMode === "list"
                        clip: true; spacing: 4; model: mediaLibraryController.browserModel; delegate: mediaDelegate
                        ScrollBar.vertical: XScrollBar {}
                        Keys.onPressed: function(event) { if (event.key === Qt.Key_A && event.modifiers & Qt.ControlModifier) { mediaLibraryController.selectAllVisible(); event.accepted = true } }
                    }
                    Column {
                        anchors.centerIn: parent; width: parent.width - 24; spacing: 9; visible: grid.count === 0
                        Text { width: parent.width; text: page.webMode ? page.viewState.webProvider : page.viewState.busy ? "Leyendo tus medios…" : "Sin medios"; color: theme.colors.text; font.pixelSize: 16; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
                        Text { width: parent.width; text: page.webMode ? (page.viewState.webNeedsKey ? "Conecta tu clave API para buscar en este catálogo." : page.viewState.webStatus) : page.viewState.busy ? "Los archivos aparecen mientras avanza la indexación." : page.viewState.itemCount ? "No hay archivos con estos filtros." : "Indexa una carpeta o arrastra tus archivos aquí."; color: theme.colors.textMuted; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
                    }
                    DropArea {
                        anchors.fill: parent
                        onDropped: function(drop) { if (drop.hasUrls) { mediaLibraryController.linkDroppedPaths(drop.urls); drop.acceptProposedAction() } }
                        Rectangle { anchors.fill: parent; radius: 12; visible: parent.containsDrag; color: Qt.rgba(0.1, 0.6, 0.7, 0.18); border.color: theme.colors.accent }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: page.viewState.visibleCount + " medios · " + page.viewState.selectedCount + " seleccionados"; color: theme.colors.textDim; font.pixelSize: 9; Layout.fillWidth: true }
                    XSlider { visible: page.viewState.viewMode === "grid"; Layout.preferredWidth: 75; from: 90; to: 220; value: page.viewState.tileSize; onMoved: mediaLibraryController.setBrowserValue("tileSize", value) }
                }
                RowLayout {
                    visible: page.webMode; Layout.fillWidth: true
                    XButton { text: "Anterior"; compact: true; kind: "ghost"; enabled: page.viewState.webPage > 1 && !page.viewState.webBusy; onClicked: mediaLibraryController.searchWeb(page.viewState.webPage - 1) }
                    Text { text: page.viewState.webPage; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; color: theme.colors.textDim }
                    XButton { text: "Siguiente"; compact: true; kind: "ghost"; enabled: grid.count > 0 && !page.viewState.webBusy; onClicked: mediaLibraryController.searchWeb(page.viewState.webPage + 1) }
                }
                XButton {
                    visible: !page.webMode && page.viewState.selectedCount > 0
                    Layout.fillWidth: true; text: "Organizar selección  ···"; compact: true; kind: "secondary"; enabled: page.viewState.selectedCount > 0
                    onClicked: selectionMenu.open()
                    Menu {
                        id: selectionMenu
                        MenuItem { text: "Nueva colección con la selección"; onTriggered: mediaLibraryController.createCollection() }
                        Instantiator {
                            model: page.viewState.collections || []
                            delegate: MenuItem { text: "Añadir a " + modelData.name; onTriggered: mediaLibraryController.addToCollection(modelData.key) }
                            onObjectAdded: function(index, object) { selectionMenu.insertItem(index + 1, object) }
                            onObjectRemoved: function(index, object) { selectionMenu.removeItem(object) }
                        }
                        MenuItem { text: "Quitar de esta colección"; enabled: page.viewState.scope.indexOf("collection:") === 0; onTriggered: mediaLibraryController.removeFromCollection() }
                        MenuItem { text: "Copiar rutas"; onTriggered: mediaLibraryController.copySelectedPath() }

                    }
                }
            }
        }
        XCard {
            id: inspectorPanel
            objectName: "libraryInspectorPanel"
            visible: page.viewState.inspectorVisible
            SplitView.preferredWidth: page.viewState.inspectorPanelWidth
            SplitView.minimumWidth: 280
            SplitView.maximumWidth: 520
            onVisibleChanged: if (!visible) { if (inspector.enlarged) inspector.toggleExpand(); inspector.pause() }
            onWidthChanged: if (visible && width >= 280) inspectorWidthSave.restart()
            Timer { id: inspectorWidthSave; interval: 350; onTriggered: if (inspectorPanel.visible && inspectorPanel.width >= 280) mediaLibraryController.savePanelWidth("inspector", inspectorPanel.width) }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Vista previa y detalles"; Layout.fillWidth: true; color: theme.colors.text; font.pixelSize: 15; font.weight: Font.DemiBold }
                    XButton { text: "×"; implicitWidth: 30; Layout.preferredWidth: 30; leftPadding: 5; rightPadding: 5; font.pixelSize: 18; compact: true; kind: "ghost"; Accessible.name: "Ocultar vista previa"; onClicked: mediaLibraryController.setPanelVisible("inspector", false) }
                }
                MediaPreview {
                    id: inspector; compactControls: true; objectName: "libraryInteractivePreview"
                    Layout.fillWidth: true; Layout.preferredHeight: Math.min(width * 9 / 16 + 91, Math.max(150, page.height * 0.44)); Layout.minimumHeight: 140
                    playerObjectName: "libraryPreviewPlayer"
                    active: page.visible && page.viewState.inspectorVisible
                    kind: page.selected.kind || "Video"
                    source: page.hasMedia && page.viewState.inspectorVisible ? page.selected.previewSource || "" : ""
                    title: page.selected.name || ""
                    poster: page.selected.thumbnailSource || ""
                    waveform: page.webMode ? (page.selected.kind === "Audio" ? page.selected.thumbnailSource || "" : "") : page.viewState.waveformSource || ""
                    onRetryRequested: reload()
                }
                ScrollView {
                    id: details; objectName: "libraryMetadata"; Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 60; contentWidth: availableWidth; clip: true
                    ScrollBar.vertical: XScrollBar {}
                    ColumnLayout {
                        width: Math.max(0, details.availableWidth - 14); spacing: 5
                        Text { Layout.fillWidth: true; text: page.selected.name || "Información técnica"; color: theme.colors.text; font.pixelSize: 14; font.weight: Font.DemiBold; wrapMode: Text.WrapAnywhere }
                        Text { visible: !page.hasMedia; Layout.fillWidth: true; text: "Explora una carpeta o colección. Usa Ctrl / Shift para seleccionar varios archivos y arrástralos a tu editor."; color: theme.colors.textDim; font.pixelSize: 11; wrapMode: Text.WordWrap }
                        Repeater {
                            model: page.webMode && page.hasMedia ? [["Origen", page.selected.provider], ["Autor", page.selected.creator], ["Licencia", page.selected.license], ["Resolución", page.selected.dimensions], ["Duración", page.selected.durationLabel]] : page.hasMedia ? [
                                ["Formato", page.selected.formatLabel], ["Duración", page.selected.durationLabel],
                                ["Tamaño", page.selected.sizeLabel], ["Resolución", page.selected.dimensions],
                                ["Video", page.selected.videoCodec], ["Fotogramas", page.selected.frameRate],
                                ["Audio", page.selected.audioCodec], ["Muestreo", page.selected.sampleRate],
                                ["Canales", page.selected.channels], ["Bitrate", page.selected.totalBitrate],
                                ["Modificado", page.selected.modified]] : []
                            delegate: RowLayout {
                                Layout.fillWidth: true; spacing: 10
                                Text { text: modelData[0]; Layout.preferredWidth: 82; color: theme.colors.textMuted; font.pixelSize: 11 }
                                Text { text: String(modelData[1] || "—"); Layout.fillWidth: true; color: theme.colors.text; font.pixelSize: 11; wrapMode: Text.WrapAnywhere }
                            }
                        }
                        Text { visible: page.hasMedia; text: page.selected.metadataSummary || ""; Layout.fillWidth: true; color: theme.colors.textDim; font.pixelSize: 10; wrapMode: Text.WordWrap }

                        Text { visible: page.hasMedia; text: page.webMode ? page.selected.pageUrl || "" : page.selected.path || ""; Layout.fillWidth: true; color: theme.colors.textDim; font.pixelSize: 9; wrapMode: Text.WrapAnywhere }
                    }
                }
                GridLayout {
                    objectName: "libraryLocalActions"
                    columns: 2; rowSpacing: 6; columnSpacing: 6
                    visible: page.hasMedia && !page.webMode; Layout.fillWidth: true

                    FileDragHandle { Layout.fillWidth: true; paths: page.viewState.selectedCount > 0 ? mediaLibraryController.chosenPaths() : (page.selected.path ? [page.selected.path] : []); label: "Arrastrar selección" }
                    XButton { Layout.fillWidth: true; text: "Enviar a Premiere"; compact: true; kind: "secondary"; onClicked: { var paths = mediaLibraryController.chosenPaths(); if (!paths.length && page.selected.path) paths = [page.selected.path]; premiereController.sendMany(paths, false) } }
                    XButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "Ubicación"; implicitHeight: 30; compact: true; kind: "ghost"; onClicked: mediaLibraryController.openSelected() }
                    XButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "Crear subclip"; implicitHeight: 30; compact: true; kind: "ghost"; enabled: page.temporal; onClicked: { inspector.pause(); trimDialog.open() } }


                }
                RowLayout {
                    visible: page.hasMedia && page.webMode; Layout.fillWidth: true; spacing: 5
                    XButton { Layout.fillWidth: true; text: "Ver origen"; compact: true; kind: "ghost"; onClicked: mediaLibraryController.openWebSource() }
                    XButton { Layout.fillWidth: true; text: "Copiar créditos"; compact: true; kind: "ghost"; onClicked: mediaLibraryController.copyWebCredits() }
                }
                RowLayout {
                    visible: page.hasMedia && page.webMode; Layout.fillWidth: true; spacing: 5
                    FileDragHandle { paths: page.viewState.webFile ? [page.viewState.webFile] : []; label: "Arrastrar descarga" }
                    XButton { Layout.fillWidth: true; text: page.viewState.webDownloading ? "Cancelar" : page.selected.provider === "Freesound" ? "Bajar previa MP3" : "Descargar"; compact: true; onClicked: page.viewState.webDownloading ? mediaLibraryController.cancelWebDownload() : mediaLibraryController.downloadWeb(false) }

                }
            }
        }
    }
    Text { Layout.fillWidth: true; text: page.webMode ? page.viewState.webStatus : page.viewState.busy ? page.viewState.status : page.viewState.visibleCount + " medios"; elide: Text.ElideRight; color: theme.colors.textDim; font.pixelSize: 10 }
    Menu {
        id: sourcesBlankMenu; objectName: "librarySourcesBlankMenu"
        MenuItem {
            objectName: "libraryShowHiddenFolders"
            text: "Mostrar ocultos"
            enabled: page.viewState.hiddenFolderCount > 0
            onTriggered: mediaLibraryController.restoreHiddenFolders()
        }
    }
    Menu {
        id: folderContextMenu; objectName: "libraryFolderContextMenu"
        MenuItem { text: "Cambiar color…"; onTriggered: mediaLibraryController.chooseFolderColor(page.contextFolder) }
        MenuItem { text: "Restablecer color"; onTriggered: mediaLibraryController.setFolderColor(page.contextFolder, "") }
        MenuSeparator {}
        MenuItem { text: "Ocultar y excluir del índice"; onTriggered: mediaLibraryController.setFolderExcluded(page.contextFolder, true) }
    }
    Component {
        id: mediaDelegate
        Rectangle {
            id: tile
            property bool gridMode: GridView.view !== null
            width: gridMode ? grid.cellWidth - 7 : list.width - 14; height: gridMode ? grid.cellHeight - 7 : 58
            radius: 9; color: model.chosen ? theme.colors.surfaceSoft : fileMouse.containsMouse ? theme.colors.surfaceRaised : "transparent"
            border.color: model.chosen ? theme.colors.accent : "transparent"
            Rectangle {
                id: thumb
                x: 6; y: 6; width: tile.gridMode ? parent.width - 12 : 46; height: tile.gridMode ? parent.height - 68 : 46
                radius: 6; color: theme.colors.surfaceRaised; clip: true
                Image { anchors.fill: parent; source: model.thumbnailSource || ""; fillMode: Image.PreserveAspectFit; asynchronous: true; sourceSize.width: 320 }
                Text { anchors.centerIn: parent; visible: !model.thumbnailSource; text: model.kind === "Audio" ? "♫" : "◈"; color: theme.colors.accent; font.pixelSize: 22 }
            }
            Column {
                x: tile.gridMode ? 8 : 60; y: tile.gridMode ? thumb.y + thumb.height + 6 : 10
                width: parent.width - x - 8; spacing: 4
                Text { width: parent.width - (tile.gridMode ? 0 : 85); text: model.name; elide: Text.ElideRight; maximumLineCount: tile.gridMode ? 2 : 1; wrapMode: tile.gridMode ? Text.WrapAtWordBoundaryOrAnywhere : Text.NoWrap; color: theme.colors.text; font.pixelSize: 13 }
                Text { width: parent.width - (tile.gridMode ? 0 : 85); text: tile.gridMode ? model.extension + " · " + (model.kind === "Imagen" ? model.sizeLabel : model.durationLabel) : model.durationLabel; elide: Text.ElideRight; color: theme.colors.textMuted; font.pixelSize: 11 }
            }
            Text { visible: !tile.gridMode; anchors.right: parent.right; anchors.rightMargin: 8; y: 13; width: 78; text: model.extension + "\n" + model.sizeLabel; horizontalAlignment: Text.AlignRight; color: theme.colors.textMuted; font.pixelSize: 11; elide: Text.ElideRight }
            MouseArea {
                id: fileMouse; anchors.fill: parent; hoverEnabled: true
                property point downAt
                property bool dragStarted: false
                onPressed: function(mouse) {
                    dragStarted = false
                    downAt = Qt.point(mouse.x, mouse.y)
                    if (!model.chosen || mouse.modifiers) mediaLibraryController.chooseItem(model.path, Boolean(mouse.modifiers & Qt.ControlModifier), Boolean(mouse.modifiers & Qt.ShiftModifier))
                    tile.gridMode ? grid.forceActiveFocus() : list.forceActiveFocus()
                }
                onClicked: function(mouse) { if (!mouse.modifiers) mediaLibraryController.chooseItem(model.path, false, false) }
                onDoubleClicked: { mediaLibraryController.chooseItem(model.path, false, false); if (page.temporal) { mediaLibraryController.setPanelVisible("inspector", true); inspector.play() } }
                onPositionChanged: function(mouse) { if (pressed && !dragStarted && Math.abs(mouse.x - downAt.x) + Math.abs(mouse.y - downAt.y) > Qt.styleHints.startDragDistance) { dragStarted = true; mediaLibraryController.startDrag() } }
            }
            ToolButton {
                anchors.right: parent.right; anchors.top: parent.top; width: 28; height: 28
                visible: !page.webMode && (model.isFavorite || fileMouse.containsMouse || hovered)
                onClicked: mediaLibraryController.toggleFavorite(model.path)
                contentItem: Text { text: model.isFavorite ? "★" : "☆"; color: theme.colors.accent; font.pixelSize: 18; horizontalAlignment: Text.AlignHCenter }
                background: Rectangle { radius: 6; color: theme.colors.surfaceRaised }
            }
        }
    }
    Popup {
        id: trimDialog; objectName: "clipSelectionDialog"; anchors.centerIn: Overlay.overlay; width: Math.min(820, page.width - 30); height: Math.min(650, Overlay.overlay.height - 28); modal: true; padding: 18
        onOpened: { inspector.pause(); clipPreview.seek(page.viewState.clipIn) }
        onClosed: clipPreview.pause()
        background: Rectangle { color: theme.colors.surface; radius: 18; border.color: theme.colors.border }
        ColumnLayout {
            anchors.fill: parent; spacing: 12
            Text { text: "Crear subclip · " + (page.selected.name || ""); Layout.fillWidth: true; elide: Text.ElideRight; color: theme.colors.text; font.pixelSize: 17 }
            ClipPreview {
                id: clipPreview; objectName: "clipSelectionPreview"
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 100; Layout.preferredHeight: 250
                source: trimDialog.visible ? page.selected.previewSource || "" : ""
                poster: page.selected.thumbnailSource || ""
                audioOnly: page.selected.kind === "Audio" || page.viewState.clipMode === "Solo audio"
                muted: page.viewState.clipMode === "Solo video"
                inPoint: page.viewState.clipIn; outPoint: page.viewState.clipOut
            }
            PremiereTimeline {
                id: timeline; Layout.fillWidth: true; Layout.preferredHeight: 170
                duration: page.selected.duration || 0; inPoint: page.viewState.clipIn; outPoint: page.viewState.clipOut; playhead: clipPreview.mediaPlayer.position / 1000
                filmstripSource: page.viewState.filmstripSource; waveformSource: page.viewState.waveformSource; fallbackSource: page.selected.thumbnailSource || ""
                filmstripBusy: page.viewState.filmstripBusy; waveformBusy: page.viewState.waveformBusy
                onSeekRequested: function(value) { clipPreview.seek(value) }
                onInPointMoved: function(value) { mediaLibraryController.setValue("clipIn", value); clipPreview.seek(value) }
                onOutPointMoved: function(value) { mediaLibraryController.setValue("clipOut", value); clipPreview.seek(value) }
            }
            XComboBox { Layout.fillWidth: true; model: page.selected.kind === "Audio" ? ["Solo audio"] : ["Video + audio", "Solo video", "Solo audio"]; currentIndex: Math.max(0, model.indexOf(page.viewState.clipMode)); onActivated: mediaLibraryController.setValue("clipMode", currentText) }
            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: page.viewState.busy ? page.viewState.status : page.viewState.lastClipPath ? "Subclip guardado en tu biblioteca." : "El original se conserva."; color: theme.colors.textDim; font.pixelSize: 11; wrapMode: Text.WordWrap }
                XButton { text: "Guardar"; compact: true; enabled: !page.viewState.busy; onClicked: { clipPreview.pause(); mediaLibraryController.createClip() } }
                XButton { text: "Cerrar"; compact: true; kind: "ghost"; onClicked: trimDialog.close() }
            }
        }
    }
}
