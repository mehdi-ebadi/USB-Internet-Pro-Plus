#define MyAppName "USB Internet Pro Plus"
#define MyAppVersion "1.0.6"
#define MyAppPublisher "USB Internet Pro Plus"

[Setup]
AppId={{A02CEEA3-D714-4B33-A366-9C6E44FB7439}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppCopyright=Freeware
DefaultDirName={autopf}\USB Internet Pro Plus
DefaultGroupName={#MyAppName}
OutputDir=Output
OutputBaseFilename=USB-Internet-Pro-Plus-Setup-{#MyAppVersion}
ArchitecturesInstallIn64BitMode=x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
UninstallDisplayName={#MyAppName}
Uninstallable=yes
SetupLogging=yes
SetupIconFile=USB-Internet-Pro-Plus.ico
VersionInfoVersion=1.0.6.0
VersionInfoProductName={#MyAppName}
VersionInfoDescription=USB tethering diagnostics and Android MTP helper
DisableProgramGroupPage=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "USB-Internet-Pro-Plus.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "Run-USB-Internet-Pro-Plus.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "راهنمای-فارسی.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "CHANGELOG-AND-ROADMAP.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "USB-Internet-Pro-Plus.ico"; DestDir: "{app}"; Flags: ignoreversion

[Tasks]
Name: "desktopicon"; Description: "ایجاد میانبر روی دسکتاپ"; GroupDescription: "میانبرها:"

[Icons]
Name: "{group}\USB Internet Pro Plus"; Filename: "{app}\Run-USB-Internet-Pro-Plus.bat"; IconFilename: "{app}\USB-Internet-Pro-Plus.ico"
Name: "{commondesktop}\USB Internet Pro Plus"; Filename: "{app}\Run-USB-Internet-Pro-Plus.bat"; IconFilename: "{app}\USB-Internet-Pro-Plus.ico"; Tasks: desktopicon

[Run]
Filename: "{app}\Run-USB-Internet-Pro-Plus.bat"; IconFilename: "{app}\USB-Internet-Pro-Plus.ico"; Description: "اجرای USB Internet Pro Plus"; Flags: postinstall nowait skipifsilent
