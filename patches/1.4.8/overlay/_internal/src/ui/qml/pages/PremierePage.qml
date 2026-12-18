import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

ScrollView {
    id: page
    objectName: "premiereIntegrationPage"
    required property var integration
    readonly property var viewState: integration.state
    contentWidth: availableWidth
    clip: true
    ScrollBar.vertical: XScrollBar {}
    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
    ColumnLayout {
        width: page.availableWidth - 12
        spacing: 16
        Text { text: "Premiere Pro"; color: theme.colors.text; font.pixelSize: 25; font.weight: Font.DemiBold }
        Text { Layout.fillWidth: true; text: "Envía descargas y archivos de tu biblioteca al proyecto o a la línea de tiempo de Premiere."; color: theme.colors.textMuted; wrapMode: Text.WordWrap }
        XCard {
            Layout.fillWidth: true; implicitHeight: setupContent.implicitHeight + 32
            ColumnLayout {
                id: setupContent; anchors.fill: parent; anchors.margins: 16; spacing: 12
                Text { text: "1 · Preparar la integración"; color: theme.colors.text; font.pixelSize: 17 }
                Text { Layout.fillWidth: true; text: "El panel se instala para tu usuario y conecta esta edición de Xomacito con Premiere Pro. Premiere Pro debe estar instalado."; color: theme.colors.textMuted; wrapMode: Text.WordWrap }
                Text { text: "Panel de Premiere: " + (page.viewState.installed ? "v" + page.viewState.panelVersion : "pendiente de instalar"); color: page.viewState.installed ? theme.colors.success : theme.colors.warning }
                Text { text: "Puente de conexión: " + (page.viewState.runtimeAvailable ? "incluido" : "no disponible en este entorno"); color: page.viewState.runtimeAvailable ? theme.colors.success : theme.colors.warning }
                Text { text: "Permiso CEP: " + (page.viewState.debugEnabled ? "configurado" : "se configura al instalar"); color: theme.colors.textMuted }
                Text { Layout.fillWidth: true; text: "Instalar componentes copia el panel incluido y activa el permiso de extensiones CEP sin firma en las preferencias de Adobe de tu usuario."; color: theme.colors.textDim; wrapMode: Text.WordWrap; font.pixelSize: 11 }
                Flow {
                    Layout.fillWidth: true; spacing: 8
                    XButton { objectName: "installPremiereComponents"; text: page.viewState.busy ? "Instalando…" : page.viewState.installed ? "Reparar componentes" : "Instalar componentes de Premiere"; enabled: !page.viewState.busy; onClicked: page.integration.install() }
                    XButton { text: "Comprobar componentes"; kind: "secondary"; enabled: !page.viewState.busy; onClicked: page.integration.refreshInstallation() }
                    XButton { text: "Carpeta del panel"; kind: "ghost"; enabled: page.viewState.installed; onClicked: page.integration.openPanelFolder() }
                }
            }
        }
        XCard {
            Layout.fillWidth: true; implicitHeight: connectionContent.implicitHeight + 32
            ColumnLayout {
                id: connectionContent; anchors.fill: parent; anchors.margins: 16; spacing: 12
                Text { text: "2 · Vincular Premiere"; color: theme.colors.text; font.pixelSize: 17 }
                Text { Layout.fillWidth: true; text: "Después de instalar, reinicia Premiere. Abre Ventana → Extensiones (o Extensiones heredadas) → Xomacito Importer. Abre un proyecto y pulsa el botón de vínculo del panel."; color: theme.colors.textMuted; wrapMode: Text.WordWrap }
                RowLayout {
                    Rectangle { width: 10; height: 10; radius: 5; color: page.viewState.connected ? theme.colors.success : theme.colors.warning }
                    Text { Layout.fillWidth: true; text: page.viewState.status; color: theme.colors.text; wrapMode: Text.WordWrap }
                }
                Text { visible: page.viewState.connected; text: "Proyecto: " + page.viewState.project; color: theme.colors.textMuted }
                Text { visible: page.viewState.connected; text: "Secuencia: " + (page.viewState.sequence || "ninguna abierta"); color: theme.colors.textMuted }
                RowLayout {
                    XButton { objectName: "startPremiereBridge"; text: page.viewState.listening ? "Puente activo" : "Iniciar conexión"; enabled: !page.viewState.listening; onClicked: page.integration.startServer() }
                    XButton { text: "Detener conexión"; kind: "ghost"; enabled: page.viewState.listening; onClicked: page.integration.stopServer() }
                }
                XSwitch { text: "Enviar automáticamente las nuevas descargas al proyecto vinculado"; checked: page.viewState.autoImport; onToggled: page.integration.setAutoImport(checked) }
            }
        }
        XCard {
            Layout.fillWidth: true; implicitHeight: sendingContent.implicitHeight + 32
            ColumnLayout {
                id: sendingContent; anchors.fill: parent; anchors.margins: 16; spacing: 12
                Text { text: "3 · Enviar medios"; color: theme.colors.text; font.pixelSize: 17 }
                Text { Layout.fillWidth: true; text: "Se comprueba la compatibilidad antes de enviar. Premiere organiza las importaciones en la carpeta Xomacito Imports. El panel confirma cada operación."; color: theme.colors.textMuted; wrapMode: Text.WordWrap }
                Flow {
                    Layout.fillWidth: true; spacing: 8
                    XButton { objectName: "premiereChooseFiles"; text: "Elegir archivos y enviar"; enabled: page.viewState.connected; onClicked: page.integration.chooseFiles() }
                    XButton { text: "Enviar selección de Biblioteca"; kind: "secondary"; enabled: page.viewState.connected && mediaLibraryController.state.selectedCount > 0; onClicked: page.integration.sendSelected() }
                    XButton { text: "Selección a línea de tiempo"; kind: "secondary"; enabled: page.viewState.connected && !!page.viewState.sequence && mediaLibraryController.state.selectedCount === 1; onClicked: page.integration.sendSelectedToTimeline() }
                }
                Text { visible: page.viewState.pending > 0; text: page.viewState.pending + " envío(s) esperando confirmación"; color: theme.colors.textMuted }
                Text { Layout.fillWidth: true; text: "También puedes devolver los archivos seleccionados en Premiere a la Biblioteca con el botón de envío del panel."; color: theme.colors.textDim; wrapMode: Text.WordWrap; font.pixelSize: 11 }
            }
        }
    }
}
