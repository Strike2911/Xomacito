import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var viewState: settingsController.state
    property var sections: ["General", "Cookies", "Dependencias", "Avanzado", "Acerca de"]

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 14
            XCard {
                Layout.preferredWidth: 190; Layout.fillHeight: true
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 6
                    Text { text: "OPCIONES"; color: theme.colors.primary; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 1; Layout.leftMargin: 8; Layout.bottomMargin: 6 }
                    Repeater {
                        model: page.sections
                        XButton {
                            required property string modelData
                            Layout.fillWidth: true
                            text: modelData
                            kind: viewState.section === modelData ? "primary" : "ghost"
                            onClicked: settingsController.setValue("section", modelData)
                        }
                    }
                    Item { Layout.fillHeight: true }
                    Text { Layout.fillWidth: true; text: "Xomacito " + appController.version; color: theme.colors.textDim; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter }
                }
            }
            XCard {
                Layout.fillWidth: true; Layout.fillHeight: true
                StackLayout {
                    anchors.fill: parent; anchors.margins: 18; clip: true
                    currentIndex: Math.max(0, page.sections.indexOf(viewState.section))
                    ScrollView { id: generalScroll; contentWidth: availableWidth; background: Item {} ScrollBar.horizontal.policy: ScrollBar.AlwaysOff; ScrollBar.vertical: XScrollBar {} Loader { width: Math.max(0, generalScroll.availableWidth - 14); sourceComponent: generalPage } }
                    ScrollView { id: cookiesScroll; contentWidth: availableWidth; background: Item {} ScrollBar.horizontal.policy: ScrollBar.AlwaysOff; ScrollBar.vertical: XScrollBar {} Loader { width: Math.max(0, cookiesScroll.availableWidth - 14); sourceComponent: cookiesPage } }
                    ScrollView { id: dependenciesScroll; contentWidth: availableWidth; background: Item {} ScrollBar.horizontal.policy: ScrollBar.AlwaysOff; ScrollBar.vertical: XScrollBar {} Loader { width: Math.max(0, dependenciesScroll.availableWidth - 14); sourceComponent: dependenciesPage } }

                    CustomThemePage { advanced: true }
                    ScrollView { id: aboutScroll; contentWidth: availableWidth; background: Item {} ScrollBar.horizontal.policy: ScrollBar.AlwaysOff; ScrollBar.vertical: XScrollBar {} Loader { width: Math.max(0, aboutScroll.availableWidth - 14); sourceComponent: aboutPage } }
                }
            }
        }
        ProgressStrip { Layout.fillWidth: true; visible: viewState.busy; value: viewState.progress; status: viewState.status; busy: viewState.busy }
    }

    Component {
        id: generalPage
        ColumnLayout {
            spacing: 14
            SectionTitle { Layout.fillWidth: true; eyebrow: "INTERFAZ"; title: "Clara, rápida y tuya"; description: "Qt Quick mantiene las páginas vivas y anima sólo cambios con significado." }
            GridLayout {
                Layout.fillWidth: true; columns: width > 650 ? 2 : 1; columnSpacing: 14; rowSpacing: 12
                XButton { text: "Personalizar tema y fondo"; kind: "secondary"; onClicked: appController.setPage(4) }
                XSwitch { text: "Animaciones y transiciones"; checked: viewState.animationsEnabled; onToggled: settingsController.setValue("animationsEnabled", checked) }
                XSwitch { text: "Modo compacto"; checked: viewState.compactMode; onToggled: settingsController.setValue("compactMode", checked) }
                XSwitch { text: "Limpiar títulos descargados"; checked: viewState.cleanTitles; onToggled: settingsController.setValue("cleanTitles", checked) }
                XSwitch {
                    objectName: "openExplorerAfterDownloadSwitch"
                    text: "Abrir Explorador al terminar una descarga"
                    checked: viewState.openExplorerAfterDownload
                    onToggled: settingsController.setValue("openExplorerAfterDownload", checked)
                }
                XSwitch {
                    objectName: "keepRunningInBackgroundSwitch"
                    text: "Mantener Xomacito en segundo plano"
                    checked: viewState.keepRunningInBackground
                    onToggled: settingsController.setValue("keepRunningInBackground", checked)
                    ToolTip.visible: hovered
                    ToolTip.text: "Al cerrar la ventana, Xomacito queda listo en la bandeja para abrir más rápido."
                }
            }
            RowLayout {
                Layout.fillWidth: true
                XButton { text: "Importar tema"; kind: "secondary"; onClicked: settingsController.importTheme() }
                XButton { text: "Eliminar tema personal"; kind: "danger"; onClicked: settingsController.deleteTheme(viewState.theme) }
                XButton { text: "Abrir carpeta de temas"; kind: "ghost"; onClicked: settingsController.openFolder("themes") }
                Item { Layout.fillWidth: true }
                XButton {
                    objectName: "repeatGuidedTourButton"
                    text: "Repetir recorrido"
                    kind: "secondary"
                    onClicked: appController.requestGuidedTour()
                }
            }
        }
    }

    Component {
        id: cookiesPage
        ColumnLayout {
            spacing: 14
            SectionTitle { Layout.fillWidth: true; eyebrow: "ACCESO"; title: "Cookies bajo tu control"; description: "Úsalas sólo en sitios que requieran sesión. Xomacito no las sube a ningún servidor." }
            XCard {
                Layout.fillWidth: true; implicitHeight: tiktokSessionControls.implicitHeight + 28
                ColumnLayout {
                    id: tiktokSessionControls
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 14; spacing: 10
                    Text { text: viewState.tiktokConnected ? "TikTok conectado" : "Conectar TikTok"; color: theme.colors.text; font.pixelSize: 16; font.bold: true }
                    Text { Layout.fillWidth: true; text: "Importa una vez la sesión exportada desde Brave o Chrome. Después, Xomacito la utiliza automáticamente en TikTok. Si caduca, vuelve a importarla."; color: theme.colors.textMuted; font.pixelSize: 12; wrapMode: Text.WordWrap }
                    RowLayout {
                        XButton { text: viewState.tiktokConnected ? "Renovar sesión de TikTok" : "Importar sesión de TikTok"; onClicked: settingsController.importTikTokSession() }
                        XButton { visible: viewState.tiktokConnected; text: "Desconectar"; kind: "ghost"; onClicked: settingsController.disconnectTikTokSession() }
                        XButton { text: "Guía de exportación"; kind: "ghost"; onClicked: settingsController.openCookieExportGuide() }
                    }
                }
            }
            LabeledControl { Layout.fillWidth: true; label: "Cookies para otros sitios"; XComboBox { Layout.fillWidth: true; model: ["No usar", "Chrome", "Edge", "Firefox", "Brave", "Opera", "Vivaldi", "Archivo Manual..."]; currentIndex: Math.max(0, find(viewState.cookiesMode)); onActivated: settingsController.setValue("cookiesMode", currentText) } }
            GridLayout {
                Layout.fillWidth: true; columns: width > 650 ? 2 : 1; columnSpacing: 12; rowSpacing: 12
                LabeledControl { Layout.fillWidth: true; label: "Perfil (opcional)"; XTextField { Layout.fillWidth: true; text: viewState.browserProfile; placeholderText: "Default, Profile 1…"; onEditingFinished: settingsController.setValue("browserProfile", text) } }
                XTextField { Layout.fillWidth: true; text: viewState.cookiesPath; placeholderText: "Ruta de cookies.txt"; onEditingFinished: settingsController.setValue("cookiesPath", text) }
                XButton { text: "Elegir cookies.txt"; kind: "secondary"; onClicked: settingsController.chooseCookiesFile() }
            }
            Text { Layout.fillWidth: true; text: "Si Windows no permite leer las cookies de Brave o Chrome, usa Archivo Manual con una exportación local de la sesión del sitio. No compartas ese archivo. El navegador debe poder reproducir el video."; color: theme.colors.textMuted; wrapMode: Text.WordWrap; font.pixelSize: 12 }
            LabeledControl { Layout.fillWidth: true; label: "Enlace para probar"; XTextField { Layout.fillWidth: true; text: viewState.cookieTestUrl; onEditingFinished: settingsController.setValue("cookieTestUrl", text) } }
            RowLayout {
                Layout.fillWidth: true
                XButton { text: "Probar acceso"; onClicked: settingsController.testCookies() }
                Item { Layout.fillWidth: true }
            }
        }
    }

    Component {
        id: dependenciesPage
        ColumnLayout {
            XCard {
                Layout.fillWidth: true; implicitHeight: cepSetup.implicitHeight + 28
                ColumnLayout {
                    id: cepSetup; anchors.fill: parent; anchors.margins: 14; spacing: 10
                    Text { text: "Xomacito Importer · Premiere Pro"; color: theme.colors.text; font.pixelSize: 17 }
                    Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Instala o repara el panel CEP y sus permisos cuando lo decidas. El transporte necesario viene incluido. Premiere Pro se instala por separado."; color: theme.colors.textMuted }
                    Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: premiereIntegration.state.status; color: theme.colors.textMuted }
                    XButton { text: premiereIntegration.state.busy ? "Instalando…" : premiereIntegration.state.installed ? "Reparar CEP" : "Instalar CEP"; enabled: !premiereIntegration.state.busy; onClicked: premiereIntegration.install() }
                }
            }

            spacing: 14
            SectionTitle { Layout.fillWidth: true; eyebrow: "MOTOR"; title: "Componentes y versiones"; description: "La revisión rápida es local; la revisión completa consulta versiones nuevas sólo cuando la solicitas." }
            RowLayout {
                Layout.fillWidth: true
                XButton { text: "Revisión rápida"; kind: "secondary"; onClicked: settingsController.refreshDependencies(false) }
                XButton { text: "Buscar actualizaciones"; onClicked: settingsController.refreshDependencies(true) }
                XButton { text: "Actualizar Xomacito"; kind: "secondary"; onClicked: appController.checkUpdates(true) }
                Item { Layout.fillWidth: true }
                XButton { text: "Abrir bin"; kind: "ghost"; onClicked: settingsController.openFolder("bin") }
            }
            ListView {
                Layout.fillWidth: true; Layout.preferredHeight: Math.max(330, contentHeight); model: settingsController.dependencyModel; spacing: 8; interactive: false
                delegate: Rectangle {
                    id: dependencyRow
                    required property string key
                    required property string name
                    required property bool installed
                    required property string localVersion
                    required property string latestVersion
                    required property string detail
                    required property string action
                    required property bool updateAvailable
                    width: ListView.view.width; height: 67; radius: 11; color: theme.colors.surfaceSoft; border.color: theme.colors.border; border.width: 1
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 11; spacing: 10
                        Rectangle { width: 10; height: 10; radius: 5; color: updateAvailable || !installed ? theme.colors.warning : theme.colors.success }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 3
                            Text { text: name; color: theme.colors.text; font.weight: Font.DemiBold }
                            Text { text: "Local: " + localVersion + (latestVersion ? "  ·  Disponible: " + latestVersion : ""); color: theme.colors.textMuted; font.pixelSize: 10 }
                        }
                        Text { text: detail; color: theme.colors.textMuted; font.pixelSize: 10 }
                        XButton { compact: true; kind: "secondary"; text: dependencyRow.action; enabled: !page.viewState.busy && ["ffmpeg", "deno", "ytdlp"].indexOf(key) >= 0; onClicked: settingsController.installDependency(key) }
                    }
                }
            }
        }
    }



    Component {
        id: aboutPage
        ColumnLayout {
            spacing: 16
            SectionTitle { Layout.fillWidth: true; eyebrow: "XOMACITO " + appController.version; title: "Descarga primero. Mejora después."; description: "Una herramienta local de Strike2911 para obtener y preparar contenido sin saltar entre aplicaciones." }
            XCard {
                Layout.fillWidth: true; implicitHeight: 160; cardColor: theme.colors.backgroundAlt
                RowLayout {
                    anchors.fill: parent; anchors.margins: 20; spacing: 20

                    ColumnLayout {
                        Layout.fillWidth: true
                        Text { text: "Motor Qt Quick + Python"; color: theme.colors.text; font.pixelSize: 20; font.weight: Font.DemiBold }
                        Text { Layout.fillWidth: true; text: "La interfaz usa render acelerado, páginas persistentes y tareas en segundo plano. Tus archivos se procesan localmente."; color: theme.colors.textMuted; wrapMode: Text.WordWrap; font.pixelSize: 11 }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                XButton { text: "GitHub"; onClicked: settingsController.openUrl("https://github.com/Strike2911/Xomacito") }
                XButton { text: "YouTube"; kind: "secondary"; onClicked: settingsController.openUrl("https://www.youtube.com/@ElStrikew") }
                XButton { text: "Ko-fi"; kind: "secondary"; onClicked: settingsController.openUrl("https://ko-fi.com/strikepoint") }
                XButton { text: "Actualizaciones"; kind: "secondary"; onClicked: appController.openReleases() }
                XButton { text: "Buscar nueva versión"; kind: "secondary"; onClicked: appController.checkUpdates(true) }
                XButton { text: "Abrir configuración"; kind: "ghost"; onClicked: settingsController.openFolder("settings") }
                Item { Layout.fillWidth: true }
            }
            Text { Layout.fillWidth: true; text: "Xomacito incluye componentes de código abierto con sus respectivas licencias. © Strike2911."; color: theme.colors.textDim; font.pixelSize: 10; wrapMode: Text.WordWrap }
        }
    }
}
