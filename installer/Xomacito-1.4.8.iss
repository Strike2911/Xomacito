#define MyAppName "Xomacito"
#define MyAppVersion "4.0.48"
#define MyAppDisplayVersion "1.4.8"
#define MyAppPublisher "Xomacito"
#define MyAppExeName "Xomacito.exe"
#define ProjectRoot ".."
#ifndef StageDir
  #define StageDir ProjectRoot + "\dist\Xomacito"
#endif

[Setup]
AppId={{8B474FFD-6C60-4B82-889E-7DD12563E7E5}
AppName={#MyAppName}
AppVersion={#MyAppDisplayVersion}
AppVerName={#MyAppName} {#MyAppDisplayVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#ProjectRoot}\release
OutputBaseFilename=Xomacito-1.4.8-Setup
SetupIconFile={#ProjectRoot}\Xomacito-icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} {#MyAppDisplayVersion}
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern dynamic
WizardSizePercent=110
; Restart Manager solicita cerrar las aplicaciones que usan estos archivos.
CloseApplications=yes
CloseApplicationsFilter=Xomacito.exe,ffmpeg.exe,ffprobe.exe
RestartApplications=no
Uninstallable=yes
CreateUninstallRegKey=yes
MinVersion=10.0.17763
VersionInfoVersion=4.0.48.0
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppDisplayVersion}
VersionInfoDescription=Xomacito 1.4.8
VersionInfoCompany={#MyAppPublisher}

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "Crear un acceso directo en el escritorio"; GroupDescription: "Accesos directos:"; Flags: unchecked

[InstallDelete]
#include "retired-runtime.iss"
Type: files; Name: "{app}\_internal\assets\progress\cat-siamese-1.png"
Type: files; Name: "{app}\_internal\assets\progress\cat-siamese-2.png"
; 1.4.8: LOVE pasa a ser un juego aparte y deja de vivir dentro de Xomacito.
Type: filesandordirs; Name: "{app}\_internal\src\ui\qml\pages\love"
Type: files; Name: "{app}\_internal\src\ui\qml\pages\LovePage.qml"
Type: files; Name: "{app}\_internal\src\ui\qml\pages\LovePage.qmlc"
Type: files; Name: "{app}\_internal\src\ui\qml\pages\LovePage.qmlc.aotstats"
Type: filesandordirs; Name: "{app}\_internal\assets\love"
; Fuente de prueba que deformaba letras en Windows.
Type: filesandordirs; Name: "{app}\_internal\src\ui\qml\fonts"

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Excludes: "*.obj,*.lib,*.prl,objects-Debug\*,objects-Release\*"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
; El acceso directo principal va directamente en Programas para que Windows
; Search lo indexe como aplicación, no como una simple carpeta.
Name: "{userprograms}\Xomacito"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\{#MyAppExeName}"; IconIndex: 0; AppUserModelID: "Xomacito.App"
Name: "{userprograms}\Desinstalar Xomacito"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Xomacito"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\{#MyAppExeName}"; IconIndex: 0; AppUserModelID: "Xomacito.App"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Abrir Xomacito"; WorkingDir: "{app}"; Flags: shellexec postinstall skipifsilent skipifdoesntexist
; La instalación silenciosa iniciada desde Xomacito vuelve a abrir únicamente
; cuando lleva el parámetro privado del actualizador.
Filename: "{app}\{#MyAppExeName}"; Parameters: "--updated"; WorkingDir: "{app}"; Flags: shellexec skipifnotsilent skipifdoesntexist; Check: IsAutoUpdate

[UninstallDelete]
; Solo elimina datos que crea Xomacito. Los videos y archivos exportados se
; guardan fuera de {app} y nunca forman parte de esta limpieza.
; Estas dos rutas son residuos de versiones antiguas. Los modelos actuales se
; conservan en {localappdata}\Xomacito\models para sobrevivir actualizaciones.
Type: filesandordirs; Name: "{app}\_internal\bin\models"
Type: filesandordirs; Name: "{app}\bin\models"
Type: filesandordirs; Name: "{userappdata}\Xomacito\cache"
Type: filesandordirs; Name: "{localappdata}\Xomacito\cache"
Type: files; Name: "{userappdata}\Xomacito\encoder_cache.json"
Type: files; Name: "{app}\*.log"
Type: files; Name: "{app}\*.tmp"

[Code]
function IsAutoUpdate: Boolean;
begin
  Result := ExpandConstant('{param:XOMACITOUPDATE|0}') = '1';
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  UserDataDir: String;
begin
  if (CurUninstallStep <> usPostUninstall) or UninstallSilent then
    exit;

  UserDataDir := ExpandConstant('{userappdata}\Xomacito');
  if DirExists(UserDataDir) and
     (MsgBox(
       '¿También deseas eliminar las preferencias, presets y temas personales de Xomacito?',
       mbConfirmation, MB_YESNO) = IDYES) then
    DelTree(UserDataDir, True, True, True);
end;
