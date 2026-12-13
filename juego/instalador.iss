[Setup]
AppId=CapybaRUN
AppName=CapybaRUN
AppVersion=0.1.0
DefaultDirName={localappdata}\CapybaRUN
DefaultGroupName=CapybaRUN
OutputDir=compilaciones
OutputBaseFilename=CapybaRUN-Instalador
UninstallDisplayIcon={app}\CapybaRUN.exe
PrivilegesRequired=lowest
MinVersion=6.1sp1
ArchitecturesAllowed=x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Files]
Source: "compilaciones\CapybaRUN.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "compilaciones\Godot-LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "compilaciones\Godot-COPYRIGHT.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\CapybaRUN"; Filename: "{app}\CapybaRUN.exe"

[Run]
Filename: "{app}\CapybaRUN.exe"; Description: "Abrir CapybaRUN"; Flags: nowait postinstall skipifsilent
