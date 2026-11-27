#define MyAppName "GAL Admin"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "GAL - Groupement des Artisans de Lubumbashi"
#define MyAppExeName "gal_admin.exe"
#define FoundedYear "2025"
#define CurrentYear GetDateTimeString("yyyy", "", "")
#if CurrentYear > FoundedYear
#define YearRange FoundedYear + "-" + CurrentYear
#else
#define YearRange FoundedYear
#endif

[Setup]
AppId={{C4E8A1B2-7D33-4F10-9A6E-2B5D8C0E4F71}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppCopyright=© {#YearRange} {#MyAppPublisher}. Tous droits réservés.
DefaultDirName={autopf}\GAL Admin
DefaultGroupName=GAL Admin
DisableProgramGroupPage=yes
OutputDir=..\build\installer
OutputBaseFilename=GAL-Admin-Setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\GAL Admin"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\GAL Admin"; Filename: "{app}\{#MyAppExeName}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Lancer GAL Admin"; Flags: nowait postinstall skipifsilent
