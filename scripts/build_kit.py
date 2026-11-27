"""Generate the standalone BAT from reviewed sources (Python standard library only)."""
from pathlib import Path
import base64
import json

ROOT = Path(__file__).resolve().parents[1]
KIT = ROOT / "kit"
files = ["START.bat", "README.txt", "workspace/main.cpp", "workspace/main.py",
         "workspace/.vscode/settings.json", "workspace/.vscode/tasks.json",
         "settings/settings.json", "settings/keybindings.json"]
# Embed bytes, not executable expressions. Existing workspace files are never replaced.
lines = ["$defaults = @{"]
for name in files:
    content = base64.b64encode((KIT / name).read_bytes()).decode("ascii")
    lines.append(f"    '{name}' = '{content}'")
lines.extend(["}", "foreach ($name in $defaults.Keys) {",
              "    $target = Join-Path $root $name",
              "    if (-not (Test-Path -LiteralPath $target)) {",
              "        New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($target)) -Force | Out-Null",
              "        [IO.File]::WriteAllBytes($target, [Convert]::FromBase64String($defaults[$name]))",
              "    }", "}"])
assets = json.loads((ROOT / "scripts/components.json").read_text())
asset_json = json.dumps(assets, separators=(",", ":"))
ps = (ROOT / "scripts/setup.ps1").read_text().replace("__DEFAULTS__", "\n".join(lines))
ps = ps.replace("__ASSETS__", "$assets = @'\n" + asset_json + "\n'@ | ConvertFrom-Json")
head = '''@echo off
setlocal DisableDelayedExpansion
set "OLY_SETUP=%~f0"
set "OLY_MODE=%~1"
powershell.exe -NoLogo -NoProfile -Command "$s=[IO.File]::ReadAllText($env:OLY_SETUP); $m='#'+' POWERSHELL'; & ([scriptblock]::Create($s.Substring($s.IndexOf($m)+$m.Length)))"
set "OLY_RESULT=%ERRORLEVEL%"
if not "%OLY_RESULT%"=="0" pause
exit /b %OLY_RESULT%
# POWERSHELL
'''
(KIT / "SETUP.bat").write_bytes((head + ps).replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8"))
print(f"Generated {KIT / 'SETUP.bat'}")
