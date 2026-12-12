; Inno Setup script for the Windows installer.
; Build:  ISCC /DAppVersion=0.1.0 installer\windows\GRID.iss
; (paths are relative to this file; expects a Release build in ..\..\build)

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

#define Artefacts "..\..\build\GRID_artefacts\Release"

[Setup]
AppId={{5E9B2C71-3A4D-4F18-B6C2-7D1E0A9F4C36}
AppName=GRID
AppVersion={#AppVersion}
AppVerName=GRID {#AppVersion}
AppPublisher=Transistor Labs
DefaultDirName={autopf}\Transistor Labs\GRID
DefaultGroupName=Transistor Labs
DisableDirPage=yes
DisableProgramGroupPage=yes
OutputDir=..\..\dist
OutputBaseFilename=GRID-{#AppVersion}-Windows-Setup
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName=GRID

[Types]
Name: "full";   Description: "VST3 plug-in"
Name: "custom"; Description: "Choose components"; Flags: iscustom

[Components]
Name: "vst3"; Description: "VST3 plug-in (Ableton Live, Bitwig, Reaper, Cubase...)"; Types: full custom

[Files]
Source: "{#Artefacts}\VST3\GRID.vst3\*"; DestDir: "{commoncf64}\VST3\GRID.vst3"; Components: vst3; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; remove the plug-in and folders left by versions released as TRoss Seq (Ticco Ross)
Type: filesandordirs; Name: "{commoncf64}\VST3\TRoss Seq.vst3"
Type: filesandordirs; Name: "{autopf}\Ticco Ross\TRoss Seq"
Type: dirifempty;     Name: "{autopf}\Ticco Ross"

[Messages]
FinishedLabel=GRID is installed.%n%nRescan plug-ins in your DAW (Ableton Live: Settings > Plug-Ins > Rescan).
