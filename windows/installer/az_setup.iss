; AZ 英语学习 — Inno Setup 6 简体中文安装脚本
; 产物路径：releases/AZ-Setup-x64.exe（文件名不带版本号，确保 latest 直链稳定）
; 用法：
;   ISCC.exe /DMyAppVersion=0.1.0 windows\installer\az_setup.iss

#ifndef MyAppVersion
  #define MyAppVersion "0.1.0"
#endif

#ifndef MyAppId
  #define MyAppId "{9E5F47D2-6E3B-4C7A-9B14-5B1E0E8D4F62}"
#endif

#ifndef MyOutputDir
  #define MyOutputDir "..\..\releases"
#endif

#ifndef MyShortcutPrefix
  #define MyShortcutPrefix ""
#endif

#define MyAppShortName "AZ"
#define MyAppDisplayName "AZ 英语学习"
#define MyAppPublisher "AZ English Learning"
#define MyAppURL "https://github.com/liquor8486/az"
#define MyAppExeName "az.exe"

[Setup]
AppId={{#MyAppId}
AppName={#MyShortcutPrefix}{#MyAppDisplayName}
AppVersion={#MyAppVersion}
AppVerName={#MyShortcutPrefix}{#MyAppDisplayName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={autopf}\{#MyAppShortName}
DefaultGroupName={#MyShortcutPrefix}{#MyAppDisplayName}
AllowNoIcons=yes
DisableWelcomePage=no
DisableDirPage=no
AlwaysShowDirOnReadyPage=yes
DisableProgramGroupPage=auto
ShowLanguageDialog=no
UsePreviousLanguage=no
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#MyOutputDir}
OutputBaseFilename=AZ-Setup-x64
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyShortcutPrefix}{#MyAppDisplayName}
VersionInfoVersion={#MyAppVersion}.0
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=AZ 英语学习安装程序
VersionInfoProductName=AZ 英语学习
VersionInfoProductVersion={#MyAppVersion}.0
VersionInfoCopyright=Copyright (C) 2026 AZ English Learning. MIT License.
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
CloseApplicationsFilter=az.exe
RestartApplications=no

[Languages]
Name: "chinesesimplified"; MessagesFile: "languages\ChineseSimplified.isl"

[CustomMessages]
chinesesimplified.DesktopIconTask=创建桌面快捷方式
chinesesimplified.LaunchApp=立即启动 AZ 英语学习
chinesesimplified.UninstallApp=卸载 AZ 英语学习

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopIconTask}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Excludes: "*.pdb,.env"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyShortcutPrefix}{#MyAppDisplayName}\{#MyShortcutPrefix}{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autoprograms}\{#MyShortcutPrefix}{#MyAppDisplayName}\{cm:UninstallApp}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyShortcutPrefix}{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchApp}"; Flags: nowait postinstall skipifsilent
