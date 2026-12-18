; FOHstick installer (Inno Setup 6) - (c) 2026 fristik.eu - apps@fristik.eu
; Built by build/build_win.ps1:  ISCC /DAppVersion=1.1.1 build/installer.iss
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#define Pkg "..\dist\FOHstick-" + AppVersion + "-windows"

[Setup]
AppId={{6B2D8C54-3F1A-4E7B-9C0D-0F057ECC0001}
AppName=FOHstick
AppVersion={#AppVersion}
AppVerName=FOHstick {#AppVersion}
AppPublisher=fristik.eu
AppPublisherURL=https://fristik.eu
AppSupportURL=https://fristik.eu
AppContact=apps@fristik.eu
DefaultDirName={autopf}\FOHstick
DefaultGroupName=FOHstick
DisableProgramGroupPage=yes
OutputDir=..\dist
OutputBaseFilename=FOHstick-{#AppVersion}-Setup
SetupIconFile=out\win\fohstick.ico
WizardImageFile=..\assets\installer-wizard.bmp
WizardSmallImageFile=..\assets\installer-small.bmp
UninstallDisplayIcon={app}\FOHstick.exe
LicenseFile=..\LICENSE
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesInstallIn64BitMode=x64compatible
VersionInfoVersion={#AppVersion}.0
VersionInfoCompany=fristik.eu
VersionInfoDescription=FOHstick installer

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
WelcomeLabel2=This will install FOHstick on your computer.%n%nIMPORTANT: formatting a USB drive with FOHstick means a COMPLETE ERASE of that drive - all data on it is permanently lost. You use the formatter at your own risk; fristik.eu is not responsible for data loss or damage to USB drives.

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"

[Files]
Source: "{#Pkg}\FOHstick.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Pkg}\ffmpeg.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Pkg}\licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion recursesubdirs
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\FOHstick"; Filename: "{app}\FOHstick.exe"; Comment: "FOHstick - fristik.eu"
Name: "{autodesktop}\FOHstick"; Filename: "{app}\FOHstick.exe"; Tasks: desktopicon; Comment: "FOHstick - fristik.eu"

[Run]
Filename: "{app}\FOHstick.exe"; Description: "Launch FOHstick"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{localappdata}\fristik.eu"
