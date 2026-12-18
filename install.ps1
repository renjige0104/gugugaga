[CmdletBinding()]
param([string]$InstallRoot, [switch]$NoLaunch, [switch]$CheckOnly)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Get-GuguArchitecture {
    param([string]$NativeArchitecture, [string]$ProcessArchitecture)
    $architecture = $NativeArchitecture
    if ([string]::IsNullOrWhiteSpace($architecture)) { $architecture = $ProcessArchitecture }
    switch ($architecture.ToUpperInvariant()) {
        'AMD64' { return 'x64' }
        'ARM64' { return 'arm64' }
        default { throw 'This package requires 64-bit Windows 10/11 (Intel/AMD x64 or ARM64). 32-bit Windows is not supported.' }
    }
}

function Get-GuguPeMachine {
    param([string]$Path)
    $stream = [IO.File]::OpenRead($Path)
    $reader = New-Object IO.BinaryReader($stream)
    try {
        if ($stream.Length -lt 64 -or $reader.ReadUInt16() -ne 0x5A4D) { throw "Not a Windows application: $Path" }
        $stream.Position = 60
        $offset = $reader.ReadUInt32()
        if ($offset -gt $stream.Length - 6) { throw 'Damaged Windows executable header.' }
        $stream.Position = $offset
        if ($reader.ReadUInt32() -ne 0x00004550) { throw 'Damaged Windows executable signature.' }
        return $reader.ReadUInt16()
    } finally { $reader.Dispose(); $stream.Dispose() }
}

function Get-GuguSha256 {
    param([string]$Path)
    $stream = [IO.File]::OpenRead($Path)
    $algorithm = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
    finally { $algorithm.Dispose(); $stream.Dispose() }
}

function Assert-GuguPackage {
    param($Package, [string]$Architecture)
    if ($Package.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or [long]$Package.bytes -lt 1000000) { throw 'Invalid release checksum or size.' }
    if ($Package.root -notmatch '^GuguGaga-Windows-v[0-9.]+(?:-(?:x64|arm64))?$') { throw 'Invalid release folder name.' }
    $uri = [Uri]$Package.url
    if ($uri.Scheme -ne 'https' -or $uri.Host -ne 'github.com' -or $uri.AbsolutePath -notmatch ('^/renjige0104/gugugaga/releases/download/[^/]+/GuguGaga-Windows-[^/]+\.zip$')) { throw 'Unexpected download address. Only official GitHub releases are allowed.' }
    if ($Architecture -notin @('x64','arm64')) { throw 'Unsupported architecture.' }
}

function Get-GuguFile {
    param([string]$Uri, [string]$Path, [long]$ExpectedBytes = 0)
    if ($ExpectedBytes -gt 1048576) {
        # Bounded ranges avoid long, silent downloads on proxies that buffer large responses.
        $output = [IO.File]::Create($Path)
        try {
            [long]$offset = 0
            while ($offset -lt $ExpectedBytes) {
                [long]$end = [Math]::Min($offset + 4194303, $ExpectedBytes - 1)
                $done = $false
                for ($partAttempt = 1; $partAttempt -le 3; $partAttempt++) {
                    $output.SetLength($offset); $output.Position = $offset
                    try {
                        $partRequest = [Net.HttpWebRequest]::Create($Uri)
                        $partRequest.Timeout = 20000; $partRequest.ReadWriteTimeout = 30000
                        $partRequest.UserAgent = 'GuguGaga-Desktop-Installer'
                        $partRequest.AddRange($offset, $end)
                        $partResponse = $partRequest.GetResponse()
                        try {
                            if ([int]$partResponse.StatusCode -eq 206) {
                                $range = $partResponse.Headers['Content-Range']
                                if ($range -notmatch '^bytes (\d+)-(\d+)/(\d+)$') { throw 'Missing download range information.' }
                                if ([long]$Matches[1] -ne $offset -or [long]$Matches[2] -ne $end -or [long]$Matches[3] -ne $ExpectedBytes) { throw 'Unexpected download range.' }
                            } elseif ([int]$partResponse.StatusCode -eq 200 -and $offset -eq 0) {
                                $end = $ExpectedBytes - 1 # Server returned the complete file instead.
                            } else { throw 'The server did not return the requested download range.' }
                            $input = $partResponse.GetResponseStream()
                            try {
                                $buffer = New-Object byte[] 65536
                                [long]$received = 0
                                while (($count = $input.Read($buffer,0,$buffer.Length)) -gt 0) {
                                    $received += $count
                                    if ($received -gt $end-$offset+1) { throw 'Download range exceeds the expected size.' }
                                    $output.Write($buffer,0,$count)
                                }
                                if ($received -ne $end-$offset+1) { throw 'Download range was interrupted.' }
                            } finally { $input.Dispose() }
                        } finally { $partResponse.Dispose() }
                        $done = $true; break
                    } catch {
                        if ($partAttempt -eq 3) { throw "Download interrupted at $offset bytes: $($_.Exception.Message)" }
                        Write-Host "Retrying current download segment ($partAttempt/3)..."
                    }
                }
                if (-not $done) { throw 'Download could not be completed.' }
                $offset = $end + 1
                Write-Host ('Downloaded: ' + [Math]::Round($offset/1MB) + ' / ' + [Math]::Round($ExpectedBytes/1MB) + ' MB')
            }
        } finally { $output.Dispose() }
        return
    }
    for ($attempt = 1; $attempt -le 3; $attempt++) {
        try {
            # HttpWebRequest inherits Windows proxy settings, including configured local proxies.
            $request = [Net.HttpWebRequest]::Create($Uri)
            $request.Timeout = 20000
            $request.ReadWriteTimeout = 60000
            $request.UserAgent = 'GuguGaga-Desktop-Installer'
            $response = $request.GetResponse()
            try {
                $inputStream = $response.GetResponseStream()
                $outputStream = [IO.File]::Create($Path)
                try { $inputStream.CopyTo($outputStream) } finally { $outputStream.Dispose(); $inputStream.Dispose() }
            } finally { $response.Dispose() }
            return
        } catch {
            if ($attempt -eq 3) { throw "Download failed after 3 attempts. Check access to GitHub Releases and raw.githubusercontent.com. Details: $($_.Exception.Message)" }
            Write-Host "Download interrupted. Retrying ($attempt/3)..."
        }
    }
}

function Assert-GuguArchive {
    param([string]$ArchivePath, [string]$Destination, [string]$PackageRoot)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($ArchivePath)
    try {
        $prefix = [IO.Path]::GetFullPath($Destination).TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar
        foreach ($entry in $archive.Entries) {
            $name = $entry.FullName.Replace('\','/')
            if ($name -notlike "$PackageRoot/*" -and $name -ne "$PackageRoot/") { throw 'The archive contains an unexpected top-level folder.' }
            if ($name.Contains(':') -or [IO.Path]::IsPathRooted($name) -or ($name.Split('/') -contains '..')) { throw 'Unsafe archive path.' }
            $target = [IO.Path]::GetFullPath([IO.Path]::Combine($Destination, $entry.FullName))
            if (-not $target.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe archive traversal path.' }
        }
    } finally { $archive.Dispose() }
}

function Install-GuguArchive {
    param([string]$ArchivePath, $Package, [string]$Architecture, [string]$TargetRoot, [string]$Version)
    Assert-GuguPackage $Package $Architecture
    if ((Get-Item -LiteralPath $ArchivePath).Length -ne [long]$Package.bytes) { throw 'Incomplete download: file size mismatch. Please retry.' }
    if ((Get-GuguSha256 $ArchivePath) -ne $Package.sha256) { throw 'Download checksum mismatch. Installation stopped; please retry.' }
    $targetRootFull = [IO.Path]::GetFullPath($TargetRoot)
    New-Item -ItemType Directory -Path $targetRootFull -Force | Out-Null
    # Extract beside the final folder, then move atomically. Existing user files are never replaced.
    $stage = Join-Path $targetRootFull ('.install-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    Assert-GuguArchive $ArchivePath $stage $Package.root
    [IO.Compression.ZipFile]::ExtractToDirectory($ArchivePath,$stage)
    $appFolder = Join-Path $stage $Package.root
    $executable = Join-Path $appFolder 'GuguGaga.exe'
    foreach ($file in @('GuguGaga.exe','resources\app.asar','icudtl.dat','ffmpeg.dll','resources.pak','v8_context_snapshot.bin','locales\en-US.pak')) {
        if (-not (Test-Path -LiteralPath (Join-Path $appFolder $file) -PathType Leaf)) { throw "The package is incomplete: missing $file" }
    }
    $expectedMachine = if ($Architecture -eq 'arm64') { 0xAA64 } else { 0x8664 }
    if ((Get-GuguPeMachine $executable) -ne $expectedMachine) { throw 'The executable architecture does not match this computer.' }
    $module = Join-Path $appFolder "resources\app.asar.unpacked\node_modules\uiohook-napi\prebuilds\win32-$Architecture\uiohook-napi.node"
    if (-not (Test-Path -LiteralPath $module) -or (Get-GuguPeMachine $module) -ne $expectedMachine) { throw 'The keyboard module is missing or has the wrong architecture.' }
    if ($Version -notmatch '^v[0-9.]+$') { throw 'Invalid version.' }
    $finalFolder = Join-Path $targetRootFull ("$Version-$Architecture-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N').Substring(0,6))
    # Both paths must stay inside this installer-created root before moving a directory.
    $safePrefix = $targetRootFull.TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar
    foreach ($path in @($appFolder,$finalFolder)) {
        if (-not [IO.Path]::GetFullPath($path).StartsWith($safePrefix,[StringComparison]::OrdinalIgnoreCase)) { throw 'Installation path escaped its destination.' }
    }
    Move-Item -LiteralPath $appFolder -Destination $finalFolder
    Remove-Item -LiteralPath $stage # Empty folder only; no recursive deletion.
    return (Join-Path $finalFolder 'GuguGaga.exe')
}

# Dot-sourcing loads functions for diagnostics and tests without downloading or launching anything.
if ($MyInvocation.InvocationName -eq '.') { return }

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $architecture = Get-GuguArchitecture $env:PROCESSOR_ARCHITEW6432 $env:PROCESSOR_ARCHITECTURE
    $windows = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    if (-not $windows.CurrentBuildNumber -or [int]$windows.CurrentBuildNumber -lt 10240) { throw 'Windows 7/8/8.1 is not supported. This desktop pet requires Windows 10 or Windows 11.' }
    if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'Windows PowerShell 5.1 or later is required.' }
    Write-Host "GuguGaga installer - Windows build $($windows.CurrentBuildNumber), $architecture"
    if ($CheckOnly) { Write-Host 'Compatibility check passed. No files were installed.'; exit 0 }
    $desktop = [Environment]::GetFolderPath('Desktop')
    if ([string]::IsNullOrWhiteSpace($desktop)) { throw 'Windows could not find your desktop folder.' }
    if ([string]::IsNullOrWhiteSpace($InstallRoot)) { $InstallRoot = Join-Path $env:LOCALAPPDATA 'Programs\GuguGaga' }
    $session = Join-Path ([IO.Path]::GetTempPath()) ('gugugaga-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $session | Out-Null
    $manifestPath = Join-Path $session 'windows-release.json'
    Write-Host '[1/4] Reading official release information...'
    Get-GuguFile 'https://raw.githubusercontent.com/renjige0104/gugugaga/main/windows-release.json' $manifestPath
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $package = $manifest.packages.$architecture
    if (-not $package) { throw "No package is available for $architecture. Please see https://github.com/renjige0104/gugugaga/releases/latest" }
    Assert-GuguPackage $package $architecture
    $archivePath = Join-Path $session 'desktop-pet.zip'
    Write-Host '[2/4] Downloading the application. Please keep this window open...'
    Get-GuguFile $package.url $archivePath ([long]$package.bytes)
    Write-Host '[3/4] Verifying and extracting the complete application...'
    $exe = Install-GuguArchive $archivePath $package $architecture $InstallRoot $manifest.version
    Write-Host '[4/4] Creating desktop shortcut...'
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut((Join-Path $desktop 'GuguGaga.lnk'))
    $shortcut.TargetPath = $exe
    $shortcut.WorkingDirectory = Split-Path -Parent $exe
    $shortcut.IconLocation = "$exe,0"
    $shortcut.Description = 'GuguGaga desktop companion - double click to start'
    $shortcut.Save()
    Write-Host "Installed successfully: $exe" -ForegroundColor Green
    if (-not $NoLaunch) {
        # Restart only this user's previous desktop-pet installations when upgrading.
        $ownedRoots = @((Join-Path $env:LOCALAPPDATA 'Programs\GuguGaga'),(Join-Path $desktop 'GuguGaga'))
        $oldDesktopName = ''+[char]0x5495+[char]0x5495+[char]0x560E+[char]0x560E+[char]0x684C+[char]0x5BA0
        $ownedRoots += Join-Path $desktop $oldDesktopName
        try {
            foreach ($oldProcess in @([Diagnostics.Process]::GetProcessesByName('GuguGaga'))) {
                $owned = $false
                try { $oldExecutable = $oldProcess.MainModule.FileName } catch { continue }
                foreach ($ownedRoot in $ownedRoots) {
                    if ($oldExecutable -and $oldExecutable.StartsWith($ownedRoot.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)) { $owned = $true }
                }
                if ($owned) { try { $oldProcess.Kill(); $oldProcess.WaitForExit(3000) | Out-Null } catch {} }
            }
        } catch { Write-Host 'An older desktop pet may still be running. Exit it from its tray menu if the new version is not visible.' }
        $started = Start-Process -FilePath $exe -WorkingDirectory (Split-Path -Parent $exe) -PassThru
        if ($started.WaitForExit(3500) -and $started.ExitCode -ne 0) { throw "The desktop pet stopped on startup (exit $($started.ExitCode)). Please keep the installation log." }
        Write-Host 'The desktop pet is starting. You can also use the GuguGaga desktop shortcut.'
    }
    Remove-Item -LiteralPath $archivePath
    Remove-Item -LiteralPath $manifestPath
    Remove-Item -LiteralPath $session # Empty folder only.
} catch {
    Write-Host "Installation stopped: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Manual download: https://github.com/renjige0104/gugugaga/releases/latest'
    Write-Host 'Please share this message, your Windows version and architecture if you need help.'
    exit 1
}
