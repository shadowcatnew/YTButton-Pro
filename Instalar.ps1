[CmdletBinding()]
param(
    [string]$PackageRoot = '',
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'YTButton Pro'),
    [switch]$NoStart,
    [switch]$NoShortcuts,
    [switch]$Quiet
)
$ErrorActionPreference = 'Stop'
try {
    if (-not $PackageRoot) { $PackageRoot = $PSScriptRoot }
    if (-not [Environment]::Is64BitOperatingSystem) { throw 'Este paquete requiere Windows de 64 bits.' }
    $PackageRoot = [IO.Path]::GetFullPath($PackageRoot)
    $InstallDir = [IO.Path]::GetFullPath($InstallDir).TrimEnd('\')
    if ($InstallDir -eq [IO.Path]::GetPathRoot($InstallDir).TrimEnd('\')) { throw 'No se puede instalar en la raíz del disco.' }
    if ($InstallDir -eq $PackageRoot.TrimEnd('\')) { throw 'Elige una carpeta de destino diferente del paquete.' }
    $files = Get-Content -LiteralPath (Join-Path $PackageRoot 'package-files.json') -Raw | ConvertFrom-Json
    $manifest = Get-Content -LiteralPath (Join-Path $PackageRoot 'manifest.json') -Raw | ConvertFrom-Json
    foreach ($relative in $files) {
        $source = Join-Path $PackageRoot $relative
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Paquete incompleto: $relative" }
        $expected = $manifest.PSObject.Properties[$relative.Replace('\', '/')].Value
        if (-not $expected -or (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $expected) {
            throw "La verificación de integridad falló: $relative"
        }
    }
    $appVersion = (Get-Content -LiteralPath (Join-Path $PackageRoot 'release.json') -Raw | ConvertFrom-Json).version
    # Solo se detienen procesos cuyo ejecutable pertenece a esta instalación.
    $ownExecutables = @((Join-Path $InstallDir 'YTButton Pro.exe'), (Join-Path $InstallDir 'node\node.exe'))
    # Migración de la edición 9 en la instalación por usuario.
    $previous = Join-Path $env:LOCALAPPDATA 'ClinicaPC-Tools'
    $migrate = $InstallDir -eq (Join-Path $env:LOCALAPPDATA 'YTButton Pro') -and (Test-Path -LiteralPath "$previous\data")
    if ($migrate) {
        $previousExe = Join-Path $previous 'Servidor de descarga YT.exe'
        if (Test-Path -LiteralPath $previousExe) {
            $ownExecutables += @($previousExe, "$previous\node\node.exe")
        }
        if (!$NoStart) {
            $state = $null
            try { $state = Invoke-RestMethod 'http://127.0.0.1:9876/updates/status' -TimeoutSec 2 } catch {}
            if ($state -and ($state.active -or $state.running)) { throw 'Espera a que termine la descarga o actualización y vuelve a instalar.' }
        }
    }
    $processes = @(Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -and $ownExecutables -contains $_.ExecutablePath })
    $processes | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    if ($processes.Count) { Start-Sleep -Milliseconds 500 }
    if (-not $NoStart) {
        $listener = Get-NetTCPConnection -LocalPort 9876 -State Listen -ErrorAction SilentlyContinue
        if ($listener) { throw 'El puerto 9876 está ocupado por otra instalación o programa. Detén ese servidor y vuelve a instalar.' }
    }
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    foreach ($relative in $files) {
        $destination = Join-Path $InstallDir $relative
        New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $PackageRoot $relative) -Destination $destination -Force
    }
    Copy-Item -LiteralPath (Join-Path $PackageRoot 'manifest.json') -Destination (Join-Path $InstallDir 'manifest.json') -Force
    New-Item -ItemType Directory -Path (Join-Path $InstallDir 'data') -Force | Out-Null
    if ($migrate -and !(Test-Path -LiteralPath "$InstallDir\installation.json")) {
        foreach ($name in @('config.json','browser.json','cookies.txt')) {
            if ((Test-Path -LiteralPath "$previous\data\$name" -PathType Leaf) -and !(Test-Path -LiteralPath "$InstallDir\data\$name")) {
                Copy-Item -LiteralPath "$previous\data\$name" -Destination "$InstallDir\data\$name"
            }
        }
    }
    foreach ($legacy in @('config.json', 'cookies.txt')) {
        $old = Join-Path $InstallDir $legacy
        $new = Join-Path $InstallDir "data\$legacy"
        if ((Test-Path -LiteralPath $old) -and -not (Test-Path -LiteralPath $new)) { Copy-Item -LiteralPath $old -Destination $new }
    }
    Set-Content -LiteralPath (Join-Path $InstallDir 'installation.json') -Encoding UTF8 -Value (
        @{ app = 'YTButton Pro'; version = $appVersion; path = $InstallDir; installedAt = (Get-Date).ToString('o') } | ConvertTo-Json)
    if (-not $NoShortcuts) {
        $shell = New-Object -ComObject WScript.Shell
        if ($migrate) {
            $oldLink = Join-Path ([Environment]::GetFolderPath('Startup')) 'Servidor de descarga YT.lnk'
            if ((Test-Path -LiteralPath $oldLink) -and $shell.CreateShortcut($oldLink).TargetPath -eq $previousExe) {
                Remove-Item -LiteralPath $oldLink
            }
        }
        $menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'YTButton Pro'
        New-Item -ItemType Directory -Path $menu -Force | Out-Null
        $shortcuts = @(
            @{ Path = (Join-Path ([Environment]::GetFolderPath('Startup')) 'YTButton Pro.lnk'); Args = '' },
            @{ Path = (Join-Path $menu 'YTButton Pro.lnk'); Args = '' },
            @{ Path = (Join-Path $menu 'Instalar botones YouTube.lnk'); Args = '--instalar-botones' },
            @{ Path = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Instalar botones YouTube.lnk'); Args = '--instalar-botones' }
        )
        foreach ($item in $shortcuts) {
            $shortcut = $shell.CreateShortcut($item.Path)
            $shortcut.TargetPath = Join-Path $InstallDir 'YTButton Pro.exe'
            $shortcut.Arguments = $item.Args
            $shortcut.WorkingDirectory = $InstallDir
            $shortcut.IconLocation = Join-Path $InstallDir 'YTButtonPro.ico'
            $shortcut.Description = 'YTButton Pro'
            $shortcut.Save()
        }
        $uninstall = $shell.CreateShortcut((Join-Path $menu 'Desinstalar.lnk'))
        $uninstall.TargetPath = Join-Path $InstallDir 'Desinstalar.cmd'
        $uninstall.WorkingDirectory = $InstallDir
        $uninstall.Save()
        $registry = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\YTButton Pro'
        New-Item -Path $registry -Force | Out-Null
        $values = @{ DisplayName = 'YTButton Pro'; DisplayVersion = $appVersion;
            Publisher = 'YTButton Pro'; InstallLocation = $InstallDir;
            DisplayIcon = (Join-Path $InstallDir 'YTButtonPro.ico');
            UninstallString = ('"{0}" -NoProfile -ExecutionPolicy Bypass -File "{1}"' -f
                (Join-Path $PSHOME 'powershell.exe'), (Join-Path $InstallDir 'Desinstalar.ps1')) }
        foreach ($name in $values.Keys) { New-ItemProperty -Path $registry -Name $name -Value $values[$name] -PropertyType String -Force | Out-Null }
    }
    if (-not $NoStart) {
        Start-Process -FilePath (Join-Path $InstallDir 'YTButton Pro.exe') -ArgumentList '--instalar-botones --elegir-navegador' -WorkingDirectory $InstallDir -WindowStyle Normal
        $ready = $false
        for ($attempt = 0; $attempt -lt 40; $attempt++) {
            try {
                $ping = Invoke-RestMethod 'http://127.0.0.1:9876/ping' -TimeoutSec 1
                if ($ping.app -eq 'YTButton Pro' -and $ping.base.TrimEnd('\') -eq $InstallDir) { $ready = $true; break }
            } catch { }
            Start-Sleep -Milliseconds 250
        }
        if (-not $ready) { throw "Se copiaron los archivos pero el servidor no pudo iniciar. Revisa $InstallDir\data\servidor.log" }
    }
    Write-Output "Instalación completada en $InstallDir"
    exit 0
} catch {
    $message = $_.Exception.Message
    if (-not $Quiet) {
        Add-Type -AssemblyName System.Windows.Forms
        [Windows.Forms.MessageBox]::Show($message, 'Instalador YTButton Pro', 'OK', 'Error') | Out-Null
    }
    Write-Error $message -ErrorAction Continue
    exit 1
}
