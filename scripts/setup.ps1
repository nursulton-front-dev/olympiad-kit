param([switch]$Prepare, [switch]$Copilot)
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetDirectoryName($env:OLY_SETUP)
if ($env:OLY_MODE -and $env:OLY_MODE -notin @('/prepare','/copilot')) { throw 'Usage: SETUP.bat [/prepare | /copilot]' }
$Prepare = $Prepare -or ($env:OLY_MODE -eq '/prepare')
$Copilot = $Copilot -or ($env:OLY_MODE -eq '/copilot')
if (-not (Test-Path -LiteralPath (Join-Path $root 'workspace'))) {
    $root = Join-Path $root 'Olympiad_Kit'
    New-Item -ItemType Directory -Path $root -Force | Out-Null
    Copy-Item -LiteralPath $env:OLY_SETUP -Destination (Join-Path $root 'SETUP.bat') -Force
}
Set-Location -LiteralPath $root
# Embedded defaults and pinned download hashes are generated from repository sources.
__DEFAULTS__
__ASSETS__
function Ensure-Asset($relative) {
    $asset = $assets | Where-Object { $_.file -eq $relative } | Select-Object -First 1
    if (-not $asset) { throw "Unknown component: $relative" }
    $target = Join-Path $root $relative
    if (Test-Path -LiteralPath $target) {
        if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -eq $asset.sha256) { return $target }
        throw "SHA-256 mismatch: $target. Remove the damaged file and retry."
    }
    New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($target)) -Force | Out-Null
    Write-Host "Downloading from official publisher: $relative"
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $part = $target + '.part'
    $savedProgress = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $asset.url -OutFile $part -TimeoutSec 900
        if ((Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash -ne $asset.sha256) { throw "Downloaded SHA-256 mismatch: $relative" }
        Move-Item -LiteralPath $part -Destination $target -Force
    } finally {
        $ProgressPreference = $savedProgress
        if (Test-Path -LiteralPath $part) { Remove-Item -LiteralPath $part -Force }
    }
    return $target
}
function Expand-Kit($name, $destination) {
    $archive = Ensure-Asset ('installers/' + $name)
    Write-Host "Preparing $name (first launch only)..."
    if (Test-Path -LiteralPath $destination) { Remove-Item -LiteralPath $destination -Recurse -Force }
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Expand-Archive -LiteralPath $archive -DestinationPath $destination -Force
    [IO.File]::WriteAllText((Join-Path $destination '.ready'), 'ok')
}
function Works($exe, $arguments) {
    try {
        $output = & $exe @arguments 2>&1
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}
try {
    if (-not [Environment]::Is64BitOperatingSystem) { throw 'Windows x64 is required.' }
    if ($Prepare) {
        foreach ($asset in $assets) { $null = Ensure-Asset $asset.file }
        Write-Host 'Offline files verified. Keep this complete folder for your own use. Run START.bat on the target Windows PC.'
        exit 0
    }
    $work = Join-Path $root 'workspace'
    $runtime = Join-Path $root 'installers\runtime'
    New-Item -ItemType Directory -Path $runtime -Force | Out-Null
    $probe = Join-Path $runtime ('probe-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $probe | Out-Null
    $cpp = Join-Path $probe 'check.cpp'
    $c = Join-Path $probe 'check.c'
    $exe = Join-Path $probe 'check.exe'
    [IO.File]::WriteAllText($cpp, '#include <bits/stdc++.h>' + "`r`n" + 'int main(){std::vector<int> v{17}; auto [x]=std::tuple<int>{v[0]}; return x==17?0:1;}')
    [IO.File]::WriteAllText($c, 'int main(void){return 0;}')
    function Test-Gcc($gxx) {
        $bin = [IO.Path]::GetDirectoryName($gxx)
        $gcc = Join-Path $bin 'gcc.exe'
        if (-not (Test-Path -LiteralPath $gcc)) { return $false }
        $oldPath = $env:PATH
        try {
            $env:PATH = $bin + ';' + $oldPath
            if (-not (Works $gxx @('-std=c++17','-O2',$cpp,'-o',$exe))) { return $false }
            if (-not (Works $exe @())) { return $false }
            if (-not (Works $gcc @($c,'-o',$exe))) { return $false }
            return (Works $exe @())
        } finally { $env:PATH = $oldPath }
    }
    $gxx = $null
    $candidates = @((Get-Command g++.exe -All -ErrorAction SilentlyContinue | ForEach-Object Source))
    $candidates += @('C:\msys64\ucrt64\bin\g++.exe','C:\msys64\mingw64\bin\g++.exe','C:\mingw64\bin\g++.exe')
    foreach ($candidate in $candidates) {
        if ((Test-Path -LiteralPath $candidate) -and (Test-Gcc $candidate)) { $gxx=$candidate; break }
    }
    if (-not $gxx) {
        $gxx = Join-Path $runtime 'gcc\mingw64\bin\g++.exe'
        if (-not (Test-Path -LiteralPath (Join-Path $runtime 'gcc\.ready'))) { Expand-Kit 'MinGW-w64-x64.zip' (Join-Path $runtime 'gcc') }
        $env:PATH = ([IO.Path]::GetDirectoryName($gxx)) + ';' + $env:PATH
        if (-not (Test-Gcc $gxx)) { throw 'Bundled GCC/G++ compile or execution check failed.' }
    }
    $env:OLY_GXX = $gxx
    $env:PATH = ([IO.Path]::GetDirectoryName($gxx)) + ';' + $env:PATH
    Write-Host "C/C++ OK: $gxx"

    $python = $null
    $pyCandidates = @((Get-Command python.exe,python3.exe -All -ErrorAction SilentlyContinue | ForEach-Object Source))
    $pyCandidates += @(Get-ChildItem -Path "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe" -ErrorAction SilentlyContinue | ForEach-Object FullName)
    $pyLauncher = Get-Command py.exe -ErrorAction SilentlyContinue
    if ($pyLauncher) {
        try {
             $found = & $pyLauncher.Source -0p 2>$null
            if ($LASTEXITCODE -eq 0) {
                foreach ($line in $found) {
                    if ($line -match '([A-Za-z]:\\.+python(?:3)?\.exe)\s*$') { $pyCandidates += $Matches[1] }
                }
            }
        } catch {}
    }
    foreach ($candidate in $pyCandidates) {
        if ($candidate -match '\\WindowsApps\\') { continue }
        if ((Test-Path -LiteralPath $candidate) -and (Works $candidate @('-c','import sys,math,collections; assert sys.version_info >= (3,9); assert sum([1,2,3]) == 6'))) { $python=$candidate; break }
    }
    if (-not $python) {
        $python = Join-Path $runtime 'python\python.exe'
        if (-not (Test-Path -LiteralPath (Join-Path $runtime 'python\.ready'))) { Expand-Kit 'Python-amd64.zip' (Join-Path $runtime 'python') }
        # Include the script directory for local imports; no pip or online packages required.
        $pth = Get-ChildItem -LiteralPath ([IO.Path]::GetDirectoryName($python)) -Filter '*._pth'
        foreach ($item in $pth) { Rename-Item -LiteralPath $item.FullName -NewName ($item.Name + '.disabled') }
        if (-not (Works $python @('-c','import sys,math,collections; assert sum([1,2,3]) == 6'))) { throw 'Bundled Python check failed.' }
    }
    $env:OLY_PYTHON = $python
    $env:PATH = ([IO.Path]::GetDirectoryName($python)) + ';' + $env:PATH
    Write-Host "Python OK: $python"
    Remove-Item -LiteralPath $probe -Recurse -Force

    $git = $null
    $gitCandidates = @((Get-Command git.exe -All -ErrorAction SilentlyContinue | ForEach-Object Source))
    $gitCandidates += @("$env:ProgramFiles\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe")
    foreach ($candidate in $gitCandidates) {
        if ((Test-Path -LiteralPath $candidate) -and (Works $candidate @('--version'))) { $git=$candidate; break }
    }
    if (-not $git) {
        $git = Join-Path $runtime 'git\cmd\git.exe'
        if (-not (Test-Path -LiteralPath (Join-Path $runtime 'git\.ready'))) { Expand-Kit 'MinGit-x64.zip' (Join-Path $runtime 'git') }
        if (-not (Works $git @('--version'))) { throw 'Bundled Git check failed.' }
    }
    $env:PATH = [IO.Path]::GetDirectoryName($git) + ';' + $env:PATH
    Write-Host "Git OK: $git"

    $code = $null
    $codeCandidates = @((Get-Command code.cmd -All -ErrorAction SilentlyContinue | ForEach-Object Source))
    $codeCandidates += @("$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd", "$env:ProgramFiles\Microsoft VS Code\bin\code.cmd")
    foreach ($candidate in $codeCandidates) {
        if (-not (Test-Path -LiteralPath $candidate)) { continue }
        # Existing Portable data overrides CLI isolation; leave that profile untouched.
        $existingData = Join-Path (Split-Path ([IO.Path]::GetDirectoryName($candidate)) -Parent) 'data'
        if (Test-Path -LiteralPath $existingData) { continue }
        try {
            $versionOutput = & $candidate --version 2>$null
            $versionLine = @($versionOutput | Where-Object { $_ -match '^\d+\.\d+\.\d+$' }) | Select-Object -First 1
            if (($LASTEXITCODE -eq 0) -and $versionLine -and ([version]$versionLine -ge [version]'1.110.0')) { $code=$candidate; break }
        } catch {}
    }
    if (-not $code) {
        $code = Join-Path $runtime 'vscode\bin\code.cmd'
        if (-not (Test-Path -LiteralPath (Join-Path $runtime 'vscode\.ready'))) { Expand-Kit 'VSCode-win32-x64.zip' (Join-Path $runtime 'vscode') }
        if (-not (Works $code @('--version'))) { throw 'Bundled VS Code check failed.' }
    }
    $env:PATH = ([IO.Path]::GetDirectoryName($code)) + ';' + $env:PATH
    Write-Host "VS Code OK: $code"
    $profile = Join-Path $root 'settings\profile'
    $extensions = Join-Path $root 'settings\extensions'
    New-Item -ItemType Directory -Path (Join-Path $profile 'User') -Force | Out-Null
    foreach ($name in @('settings.json','keybindings.json')) {
        $target = Join-Path $profile "User\$name"
        if (-not (Test-Path -LiteralPath $target)) { Copy-Item -LiteralPath (Join-Path $root "settings\$name") -Destination $target }
    }
    $profileSettingsPath = Join-Path $profile 'User\settings.json'
    $profileSettings = Get-Content -LiteralPath $profileSettingsPath -Raw | ConvertFrom-Json
    $profileSettings | Add-Member -NotePropertyName 'chat.disableAIFeatures' -NotePropertyValue (-not $Copilot) -Force
    $profileSettings | Add-Member -NotePropertyName 'git.enabled' -NotePropertyValue $true -Force
    [IO.File]::WriteAllText($profileSettingsPath, ($profileSettings | ConvertTo-Json -Depth 20), (New-Object Text.UTF8Encoding($false)))
    $settingsFile = Join-Path $work '.vscode\settings.json'
    $settings = Get-Content -LiteralPath $settingsFile -Raw | ConvertFrom-Json
    $settings | Add-Member -NotePropertyName 'python.defaultInterpreterPath' -NotePropertyValue $python -Force
    $settings | Add-Member -NotePropertyName 'C_Cpp.default.compilerPath' -NotePropertyValue $gxx -Force
    $settings | Add-Member -NotePropertyName 'cph.language.cpp.Command' -NotePropertyValue $gxx -Force
    $settings | Add-Member -NotePropertyName 'cph.language.python.Command' -NotePropertyValue $python -Force
    [IO.File]::WriteAllText($settingsFile, ($settings | ConvertTo-Json -Depth 20), (New-Object Text.UTF8Encoding($false)))
    $cli = @('--user-data-dir',$profile,'--extensions-dir',$extensions)
    $installed = @(& $code @cli --list-extensions 2>$null)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot read installed extensions.' }
    if ($installed -notcontains 'ms-vscode.cpptools') {
        Write-Host 'Installing ms-vscode.cpptools from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/ms-vscode.cpptools-1.35.6.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: ms-vscode.cpptools' }
    }
    if ($installed -notcontains 'ms-python.vscode-pylance') {
        Write-Host 'Installing ms-python.vscode-pylance from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/ms-python.vscode-pylance-2026.4.1.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: ms-python.vscode-pylance' }
    }
    if ($installed -notcontains 'ms-python.debugpy') {
        Write-Host 'Installing ms-python.debugpy from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/ms-python.debugpy-2026.6.0.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: ms-python.debugpy' }
    }
    if ($installed -notcontains 'ms-python.vscode-python-envs') {
        Write-Host 'Installing ms-python.vscode-python-envs from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/ms-python.vscode-python-envs-1.44.0.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: ms-python.vscode-python-envs' }
    }
    if ($installed -notcontains 'ms-python.python') {
        Write-Host 'Installing ms-python.python from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/ms-python.python-2026.10.0.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: ms-python.python' }
    }
    if ($installed -notcontains 'formulahendry.code-runner') {
        Write-Host 'Installing formulahendry.code-runner from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/formulahendry.code-runner-0.12.2.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: formulahendry.code-runner' }
    }
    if ($installed -notcontains 'DivyanshuAgrawal.competitive-programming-helper') {
        Write-Host 'Installing DivyanshuAgrawal.competitive-programming-helper from local VSIX...'
        & $code @cli --do-not-include-pack-dependencies --install-extension (Ensure-Asset 'vsix/DivyanshuAgrawal.competitive-programming-helper-2026.11.1795106943.vsix')
        if ($LASTEXITCODE -ne 0) { throw 'Extension installation failed: DivyanshuAgrawal.competitive-programming-helper' }
    }
    $verified = @(& $code @cli --list-extensions 2>$null)
    if ($LASTEXITCODE -ne 0) { throw 'Extension verification failed.' }
    if ($verified -notcontains 'ms-vscode.cpptools') { throw 'Missing extension: ms-vscode.cpptools' }
    if ($verified -notcontains 'ms-python.vscode-pylance') { throw 'Missing extension: ms-python.vscode-pylance' }
    if ($verified -notcontains 'ms-python.debugpy') { throw 'Missing extension: ms-python.debugpy' }
    if ($verified -notcontains 'ms-python.vscode-python-envs') { throw 'Missing extension: ms-python.vscode-python-envs' }
    if ($verified -notcontains 'ms-python.python') { throw 'Missing extension: ms-python.python' }
    if ($verified -notcontains 'formulahendry.code-runner') { throw 'Missing extension: formulahendry.code-runner' }
    if ($verified -notcontains 'DivyanshuAgrawal.competitive-programming-helper') { throw 'Missing extension: DivyanshuAgrawal.competitive-programming-helper' }
    if ($Copilot) {
        Write-Host 'AI mode requested. Use only when competition rules explicitly allow AI.'
        if ($installed -notcontains 'GitHub.copilot') {
            & $code @cli --install-extension GitHub.copilot
            if ($LASTEXITCODE -ne 0) { throw 'Copilot installation failed; it requires internet access.' }
        }
        Write-Host 'Sign in to GitHub yourself inside VS Code if requested.'
    }
    Write-Host 'All checks passed. Opening workspace...'
    & $code @cli --new-window $work
    if ($LASTEXITCODE -ne 0) { throw 'VS Code launch failed.' }
    exit 0
} catch {
    Write-Host "SETUP FAILED: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'No system security settings have been changed. See README.txt.'
    exit 1
} finally {
    if ($probe -and (Test-Path -LiteralPath $probe)) { Remove-Item -LiteralPath $probe -Recurse -Force -ErrorAction SilentlyContinue }
}
