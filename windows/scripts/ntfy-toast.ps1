$ErrorActionPreference = 'Stop'

[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] > $null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] > $null

$Message = $env:NTFY_MESSAGE | ConvertFrom-Json
$Title = [Security.SecurityElement]::Escape($(if ($Message.title) { $Message.title } else { $Message.topic }))
$Body = [Security.SecurityElement]::Escape($Message.message)

$Toast = New-Object Windows.Data.Xml.Dom.XmlDocument
$Toast.LoadXml("<toast><visual><binding template='ToastGeneric'><text>$Title</text><text>$Body</text></binding></visual></toast>")

# Windows drops toasts from unregistered app ids without an error; PowerShell's is always registered.
$PowerShellAppId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($PowerShellAppId).Show((New-Object Windows.UI.Notifications.ToastNotification $Toast))
