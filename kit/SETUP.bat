@echo off
setlocal DisableDelayedExpansion
set "OLY_SETUP=%~f0"
set "OLY_MODE=%~1"
powershell.exe -NoLogo -NoProfile -Command "$s=[IO.File]::ReadAllText($env:OLY_SETUP); $m='#'+' POWERSHELL'; & ([scriptblock]::Create($s.Substring($s.IndexOf($m)+$m.Length)))"
set "OLY_RESULT=%ERRORLEVEL%"
if not "%OLY_RESULT%"=="0" pause
exit /b %OLY_RESULT%
# POWERSHELL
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
$defaults = @{
    'START.bat' = 'QGVjaG8gb2ZmDQpzZXRsb2NhbCBEaXNhYmxlRGVsYXllZEV4cGFuc2lvbg0KY2FsbCAiJX5kcDBTRVRVUC5iYXQiDQpleGl0IC9iICVFUlJPUkxFVkVMJQ0K'
    'README.txt' = 'T0xZTVBJQUQgS0lUIHYxLjEuMCDigJQgV2luZG93cyAxMC8xMSB4NjQKCjEuINCf0L7Qu9C90L7RgdGC0YzRjiDRgNCw0YHQv9Cw0LrRg9C50YLQtSBaSVAg0LIg0LrQvtGA0L7RgtC60LjQuSDQv9GD0YLRjCDRgSDQv9GA0LDQstC+0Lwg0LfQsNC/0LjRgdC4LgoyLiDQl9Cw0L/Rg9GB0YLQuNGC0LUgU0VUVVAuYmF0LiDQntC9INC/0YDQvtCy0LXRgNC40YIg0L/RgNC+0LPRgNCw0LzQvNGLLCDQv9C+0LTQs9C+0YLQvtCy0LjRgiDQvdC10LTQvtGB0YLQsNGO0YnQuNC1CiAgINC4INC+0YLQutGA0L7QtdGCIHdvcmtzcGFjZSDQsiDQvtGC0LTQtdC70YzQvdC+0Lwg0L/RgNC+0YTQuNC70LUgVlMgQ29kZS4KMy4g0JIg0LTQsNC70YzQvdC10LnRiNC10Lwg0LfQsNC/0YPRgdC60LDQudGC0LUgU1RBUlQuYmF0LiDQkNCy0YLQvtGB0L7RhdGA0LDQvdC10L3QuNC1INCy0LrQu9GO0YfQtdC90L4uCgpGNiDigJQg0YHQvtCx0YDQsNGC0Ywg0Lgg0LfQsNC/0YPRgdGC0LjRgtGMIEMrKyAvINC30LDQv9GD0YHRgtC40YLRjCBQeXRob24g0YEg0LLQstC+0LTQvtC8INCyINGC0LXRgNC80LjQvdCw0LvQtS4KQ3RybCtTaGlmdCtCIOKAlCDRgdC+0LHRgNCw0YLRjCBDKysxNyDRgSAtTzIuCkN0cmwrQWx0K0Ig4oCUINGC0LXRgdGC0YsgQ1BIIChKdWRnZSDQstGF0L7QtNC40YIg0LIgQ1BIKS4KQ3RybCtBbHQrTiDigJQgQ29kZSBSdW5uZXIsINGC0LXRgNC80LjQvdCw0LsgQ01ELgrQntGI0LjQsdC60LAg0LrQvtC80L/QuNC70Y/RhtC40Lgg0L3QtSDQt9Cw0L/Rg9GB0LrQsNC10YIg0YHRgtCw0YDRi9C5IEVYRS4gbWFpbi5jcHAg0L3QtSDQuNC30LzQtdC90Y/QtdGC0YHRjy4KCtCf0YPQsdC70LjRh9C90YvQuSBaSVAg0L3QtSDRj9Cy0LvRj9C10YLRgdGPINC/0L7Qu9C90L7RgdGC0YzRjiDQsNCy0YLQvtC90L7QvNC90YvQvDogVlMgQ29kZSwgQy9DKyssIFB5bGFuY2UsCkNQSCwgTWluR1cg0LggR2l0INC30LDQs9GA0YPQttCw0Y7RgtGB0Y8g0L3QsNC/0YDRj9C80YPRjiDRgSDQvtGE0LjRhtC40LDQu9GM0L3Ri9GFINC40YHRgtC+0YfQvdC40LrQvtCyINC/0YDQuCDQvtGC0YHRg9GC0YHRgtCy0LjQuC4K0JvQuNGG0LXQvdC30LjQuCDQv9GA0L7Qv9GA0LjQtdGC0LDRgNC90YvRhSDQutC+0LzQv9C+0L3QtdC90YLQvtCyINC90LUg0L/QvtC30LLQvtC70Y/RjtGCINC30LXRgNC60LDQu9C40YDQvtCy0LDRgtGMINC40YUg0LfQtNC10YHRjC4KUHl0aG9uINC4INGA0LDQt9GA0LXRiNGR0L3QvdGL0LUgTUlUIFZTSVgg0L/QvtGB0YLQsNCy0LvRj9GO0YLRgdGPINCx0LXQtyDQuNC30LzQtdC90LXQvdC40LksINGBINC70LjRhtC10L3Qt9C40Y/QvNC4INCy0L3Rg9GC0YDQuC4KCtCU0LvRjyDQu9C40YfQvdC+0Lkg0L/QvtC00LPQvtGC0L7QstC60Lgg0Log0YDQsNCx0L7RgtC1INCx0LXQtyDRgdC10YLQuCDQt9Cw0YDQsNC90LXQtSDQstGL0L/QvtC70L3QuNGC0LUg0LIgQ01EOgpTRVRVUC5iYXQgL3ByZXBhcmUK0KHQutGA0LjQv9GCINGB0LrQsNGH0LDQtdGCINCS0KHQlSDQvtCx0YvRh9C90YvQtSDQutC+0LzQv9C+0L3QtdC90YLRiyDQvdC10LfQsNCy0LjRgdC40LzQviDQvtGCINGD0LbQtSDRg9GB0YLQsNC90L7QstC70LXQvdC90YvRhSDQv9GA0L7Qs9GA0LDQvNC8CtC4INC/0YDQvtCy0LXRgNC40YIgU0hBLTI1Ni4g0J/QvtGB0LvQtSDRjdGC0L7Qs9C+INC/0LXRgNC10L3QtdGB0LjRgtC1INCy0YHRjiDQv9Cw0L/QutGDINC90LAg0YHQstC+0LkgV2luZG93cy3QutC+0LzQv9GM0Y7RgtC10YAK0Lgg0LfQsNC/0YPRgdGC0LjRgtC1IFNUQVJULmJhdC4g0J3QtSDQv9GD0LHQu9C40LrRg9C50YLQtSDQu9C40YfQvdGD0Y4g0L/QsNC/0LrRgyDRgSDQv9GA0L7Qv9GA0LjQtdGC0LDRgNC90YvQvNC4INCx0LjQvdCw0YDQvdC40LrQsNC80LguCtCV0YHQu9C4INCw0YDRhdC40LIg0YPQttC1INGB0L7QtNC10YDQttC40YIg0LLRgdC1INGE0LDQudC70YsgaW5zdGFsbGVycyDQuCB2c2l4LCDQuNC90YLQtdGA0L3QtdGCINC90LUg0YLRgNC10LHRg9C10YLRgdGPLgpDb3BpbG90INC90LUg0LLQutC70Y7Rh9GR0L0g0LIg0L7RhNC70LDQudC9LdC90LDQsdC+0YAuCgrQmNCYINC+0YLQutC70Y7Rh9GR0L0g0L/QviDRg9C80L7Qu9GH0LDQvdC40Y4uINCi0L7Qu9GM0LrQviDQtdGB0LvQuCDQv9GA0LDQstC40LvQsCDRgNCw0LfRgNC10YjQsNGO0YIsINC30LDQv9GD0YHRgtC40YLQtToKU0VUVVAuYmF0IC9jb3BpbG90CtCt0YLQvtGCINGA0LXQttC40Lwg0LLQutC70Y7Rh9Cw0LXRgiDQmNCYINC4INC/0YDQuCDQvdC10L7QsdGF0L7QtNC40LzQvtGB0YLQuCDRgdGC0LDQstC40YIgR2l0SHViIENvcGlsb3Qg0YEgTWFya2V0cGxhY2UuCtCd0YPQttC90Ysg0LjQvdGC0LXRgNC90LXRgiDQuCDRgdCw0LzQvtGB0YLQvtGP0YLQtdC70YzQvdGL0Lkg0LLRhdC+0LQg0LIgR2l0SHViLiDQntCx0YvRh9C90YvQuSBTVEFSVCDRgdC90L7QstCwINCy0YvQutC70Y7Rh9Cw0LXRgiDQmNCYLgoK0JrQvtC80L/Qu9C10LrRgiDQv9GA0L7QstC10YDRj9C10YIgR0NDL0crKyDQutC+0LzQv9C40LvRj9GG0LjQtdC5INC4INC30LDQv9GD0YHQutC+0LwsIFB5dGhvbiDQstGL0L/QvtC70L3QtdC90LjQtdC8INC60L7QtNCwLApHaXQg0LggVlMgQ29kZSDigJQg0LrQvtC80LDQvdC00L7QuSAtLXZlcnNpb24uINCg0LDQsdC+0YfQuNC1INC/0YDQvtCz0YDQsNC80LzRiyDQuNC3IFBBVEgg0Lgg0YHRgtCw0L3QtNCw0YDRgtC90YvRhQrQutCw0YLQsNC70L7Qs9C+0LIg0LjRgdC/0L7Qu9GM0LfRg9GO0YLRgdGPINC/0L7QstGC0L7RgNC90L4uINCi0YDQtdCx0YPQtdGC0YHRjyBWUyBDb2RlID49IDEuMTEwLjA7INC00LvRjyDRgdGC0LDRgNC+0Lkg0LLQtdGA0YHQuNC4CtC40LvQuCDRgdGC0L7RgNC+0L3QvdC10LPQviBQb3J0YWJsZS3Qv9GA0L7RhNC40LvRjyDQuNGB0L/QvtC70YzQt9GD0LXRgtGB0Y8g0LrQvtC80L/Qu9C10LrRgtC90YvQuSBaSVAt0LLQsNGA0LjQsNC90YIuCtCf0YDQvtCz0YDQsNC80LzRiyDQuNC30LLQu9C10LrQsNGO0YLRgdGPINC+0LTQvdC+0LrRgNCw0YLQvdC+INCyIGluc3RhbGxlcnMvcnVudGltZSwg0LHQtdC3INC/0YDQsNCyINCw0LTQvNC40L3QuNGB0YLRgNCw0YLQvtGA0LAuCtCg0LDRgdGI0LjRgNC10L3QuNGPINGB0YLQsNCy0Y/RgtGB0Y8g0YLQvtC70YzQutC+INC/0YDQuCDQvtGC0YHRg9GC0YHRgtCy0LjQuCDQsiDQvtGC0LTQtdC70YzQvdC+0Lwg0L/RgNC+0YTQuNC70LUgc2V0dGluZ3MvcHJvZmlsZS4K0KHQuNGB0YLQtdC80L3Ri9C5IFBBVEgsIEV4ZWN1dGlvblBvbGljeSwg0LDQvdGC0LjQstC40YDRg9GBINC4INC+0LPRgNCw0L3QuNGH0LXQvdC40Y8g0LrQvtC80L/RjNGO0YLQtdGA0LAg0L3QtSDQvNC10L3Rj9GO0YLRgdGPLgrQlNC+0LLQtdGA0LjQtSDQuiDRgdCy0L7QtdC5INGA0LDQsdC+0YfQtdC5INC/0LDQv9C60LUg0L/RgNC4INC/0LXRgNCy0L7QvCDQvtGC0LrRgNGL0YLQuNC4IFZTIENvZGUg0L/QvtC00YLQstC10YDQtNC40YLQtSDQstGA0YPRh9C90YPRji4K0JTQu9GPINC30LDQv9GA0LXRidGR0L3QvdC+0LPQviDQv9GA0LDQstC40LvQsNC80Lgg0LfQsNC/0YPRgdC60LAg0L7QsdGA0LDRgtC40YLQtdGB0Ywg0Log0L7RgNCz0LDQvdC40LfQsNGC0L7RgNGDLCDQvdC1INC+0LHRhdC+0LTQuNGC0LUg0LfQsNC/0YDQtdGCLgrQndC1INC30LDQv9GD0YHQutCw0LnRgtC1IFNFVFVQINC40LcgWklQOyDQtNC10YDQttC40YLQtSDQvtC60L7Qu9C+IDUg0JPQkSDRgdCy0L7QsdC+0LTQvdC+0LPQviDQvNC10YHRgtCwLgoKUHl0aG9uIGVtYmVkZGFibGU6INGB0YLQsNC90LTQsNGA0YLQvdCw0Y8g0LHQuNCx0LvQuNC+0YLQtdC60LAsINC70L7QutCw0LvRjNC90YvQtSDQuNC80L/QvtGA0YLRizsg0LHQtdC3IHBpcCwgdmVudiwgVGsuCtCU0LvRjyDQv9C10YDQtdC10LfQtNCwINC/0LDQv9C60Lgg0LjQu9C4INGB0LzQtdC90YsgUHl0aG9uL0dDQyDQt9Cw0LrRgNC+0LnRgtC1INC+0LrQvdC+INC60L7QvNC/0LvQtdC60YLQsCDQuCDQt9Cw0L/Rg9GB0YLQuNGC0LUgU1RBUlQuCtCj0YHRgtCw0L3QvtCy0YnQuNC6INC90LjQutC+0LPQtNCwINC90LUg0L/QtdGA0LXQt9Cw0L/QuNGB0YvQstCw0LXRgiDRgdGD0YnQtdGB0YLQstGD0Y7RidC40LUgbWFpbi5jcHAg0LggbWFpbi5weS4KCtCf0YDQvtCy0LXRgNC60Lg6IFpJUCBDUkMsIFNIQS0yNTYg0LfQsNCz0YDRg9C30L7QuiwgSlNPTiwg0YHQuNC90YLQsNC60YHQuNGBIFBvd2VyU2hlbGwsINC30LDQstC40YHQuNC80L7RgdGC0LggVlNJWCwKQy9DKysg0LggUHl0aG9uINGH0LXRgNC10LcgV2luZSDQvdCwIExpbnV4LiDQn9C+0LvQvdGL0LkgU0VUVVAsIFZTIENvZGUg0Lgg0YDQsNGB0YjQuNGA0LXQvdC40Y8g0L3QsCDRgNC10LDQu9GM0L3Ri9GFCldpbmRvd3MgMTAvMTEg0L3QtSDRgtC10YHRgtC40YDQvtCy0LDQu9C40YHRjC4g0J/QtdGA0LXQtCDQvtC70LjQvNC/0LjQsNC00L7QuSDQv9GA0L7QstC10YDRjNGC0LUgU0VUVVAsIEY2INC4IENQSCDRgtCw0LwuCtCY0YHRhdC+0LTQvdC40LrQuCwg0LfQsNC60YDQtdC/0LvRkdC90L3Ri9C1INC40YHRgtC+0YfQvdC40LrQuCDQt9Cw0LPRgNGD0LfQutC4INC4IFNIQS0yNTY6Cmh0dHBzOi8vZ2l0aHViLmNvbS9udXJzdWx0b24tZnJvbnQtZGV2L29seW1waWFkLWtpdAo='
    'workspace/main.cpp' = 'Ly8gQ29tcGlsZTogZysrIC1zdGQ9YysrMTcgLU8yIG1haW4uY3BwIC1vIG1haW4uZXhlCi8vIENNRDogbWFpbi5leGUKLy8gUG93ZXJTaGVsbDogLlxtYWluLmV4ZQovLyBMaW51eDogZysrIC1zdGQ9YysrMTcgLU8yIG1haW4uY3BwIC1vIG1haW4gJiYgLi9tYWluCgojaW5jbHVkZSA8Yml0cy9zdGRjKysuaD4KdXNpbmcgbmFtZXNwYWNlIHN0ZDsKdXNpbmcgbGwgPSBsb25nIGxvbmc7Cgp2b2lkIHNvbHZlKCkgewoKfQoKaW50IG1haW4oKSB7CiAgICBpb3NfYmFzZTo6c3luY193aXRoX3N0ZGlvKGZhbHNlKTsKICAgIGNpbi50aWUoTlVMTCk7CiAgICBjb3V0LnRpZShOVUxMKTsKCiAgICBpbnQgdCA9IDE7CiAgICAvLyBjaW4gPj4gdDsKICAgIHdoaWxlICh0LS0pIHsKICAgICAgICBzb2x2ZSgpOwogICAgfQoKICAgIHJldHVybiAwOwp9Cg=='
    'workspace/main.py' = 'IyBSdW46IHB5dGhvbiBtYWluLnB5DQo='
    'workspace/.vscode/settings.json' = 'ew0KICAiZmlsZXMuYXV0b1NhdmUiOiAiYWZ0ZXJEZWxheSIsDQogICJmaWxlcy5hdXRvU2F2ZURlbGF5IjogNTAwLA0KICAiZmlsZXMuZW5jb2RpbmciOiAidXRmOCIsDQogICJmaWxlcy5pbnNlcnRGaW5hbE5ld2xpbmUiOiB0cnVlLA0KICAidGVybWluYWwuaW50ZWdyYXRlZC5kZWZhdWx0UHJvZmlsZS53aW5kb3dzIjogIkNvbW1hbmQgUHJvbXB0IiwNCiAgInRlcm1pbmFsLmludGVncmF0ZWQucHJvZmlsZXMud2luZG93cyI6IHsNCiAgICAiQ29tbWFuZCBQcm9tcHQiOiB7DQogICAgICAicGF0aCI6ICIke2VudjpDb21TcGVjfSIsDQogICAgICAiYXJncyI6IFsNCiAgICAgICAgIi9kIg0KICAgICAgXQ0KICAgIH0NCiAgfSwNCiAgInRlcm1pbmFsLmludGVncmF0ZWQuZW5hYmxlUGVyc2lzdGVudFNlc3Npb25zIjogZmFsc2UsDQogICJ0YXNrLnNhdmVCZWZvcmVSdW4iOiAiYWx3YXlzIiwNCiAgInRhc2sucHJvYmxlbU1hdGNoZXJzLm5ldmVyUHJvbXB0IjogdHJ1ZSwNCiAgIkNfQ3BwLmRlZmF1bHQuY3BwU3RhbmRhcmQiOiAiYysrMTciLA0KICAiQ19DcHAuZGVmYXVsdC5pbnRlbGxpU2Vuc2VNb2RlIjogIndpbmRvd3MtZ2NjLXg2NCIsDQogICJDX0NwcC5pbnRlbGxpU2Vuc2VFbmdpbmUiOiAiZGVmYXVsdCIsDQogICJDX0NwcC53b3Jrc3BhY2VQYXJzaW5nUHJpb3JpdHkiOiAibG93IiwNCiAgIkNfQ3BwLmxvZ2dpbmdMZXZlbCI6ICJFcnJvciIsDQogICJDX0NwcC5tYXhDb25jdXJyZW50VGhyZWFkcyI6IDIsDQogICJweXRob24uZGVmYXVsdEludGVycHJldGVyUGF0aCI6ICIke2VudjpPTFlfUFlUSE9OfSIsDQogICJweXRob24udGVybWluYWwuYWN0aXZhdGVFbnZpcm9ubWVudCI6IGZhbHNlLA0KICAicHl0aG9uLmV4cGVyaW1lbnRzLmVuYWJsZWQiOiBmYWxzZSwNCiAgInB5dGhvbi5hbmFseXNpcy50eXBlQ2hlY2tpbmdNb2RlIjogIm9mZiIsDQogICJweXRob24uYW5hbHlzaXMuZGlhZ25vc3RpY01vZGUiOiAib3BlbkZpbGVzT25seSIsDQogICJweXRob24uYW5hbHlzaXMuaW5kZXhpbmciOiBmYWxzZSwNCiAgInB5dGhvbi5hbmFseXNpcy5hdXRvSW1wb3J0Q29tcGxldGlvbnMiOiBmYWxzZSwNCiAgInB5dGhvbi51c2VFbnZpcm9ubWVudHNFeHRlbnNpb24iOiBmYWxzZSwNCiAgImNvZGUtcnVubmVyLnJ1bkluVGVybWluYWwiOiB0cnVlLA0KICAiY29kZS1ydW5uZXIuaWdub3JlU2VsZWN0aW9uIjogdHJ1ZSwNCiAgImNvZGUtcnVubmVyLnNhdmVGaWxlQmVmb3JlUnVuIjogdHJ1ZSwNCiAgImNvZGUtcnVubmVyLnNhdmVBbGxGaWxlc0JlZm9yZVJ1biI6IHRydWUsDQogICJjb2RlLXJ1bm5lci5maWxlRGlyZWN0b3J5QXNDd2QiOiB0cnVlLA0KICAiY29kZS1ydW5uZXIuc2hvd0V4ZWN1dGlvbk1lc3NhZ2UiOiBmYWxzZSwNCiAgImNvZGUtcnVubmVyLmV4ZWN1dG9yTWFwIjogew0KICAgICJjcHAiOiAiY2QgL2QgXCIkZGlyXCIgJiYgXCIlT0xZX0dYWCVcIiAtc3RkPWMrKzE3IC1PMiBcIiRmaWxlTmFtZVwiIC1vIFwiJGZpbGVOYW1lV2l0aG91dEV4dC5leGVcIiAmJiBcIi5cXCRmaWxlTmFtZVdpdGhvdXRFeHQuZXhlXCIiLA0KICAgICJweXRob24iOiAiXCIlT0xZX1BZVEhPTiVcIiAtdSBcIiRmdWxsRmlsZU5hbWVcIiINCiAgfSwNCiAgImNwaC5sYW5ndWFnZS5jcHAuQXJncyI6ICItc3RkPWMrKzE3IC1PMiIsDQogICJjcGgubGFuZ3VhZ2UucHl0aG9uLkNvbW1hbmQiOiAicHl0aG9uIiwNCiAgImNwaC5nZW5lcmFsLmRlZmF1bHRMYW5ndWFnZSI6ICJjcHAiLA0KICAiY3BoLmdlbmVyYWwuc2hvd0xpdmVVc2VyQ291bnQiOiBmYWxzZSwNCiAgImNwaC5nZW5lcmFsLnJldGFpbldlYnZpZXdDb250ZXh0IjogZmFsc2UsDQogICJjcGguZ2VuZXJhbC5kZWZhdWx0T25saW5lSnVkZ2UiOiBmYWxzZSwNCiAgImVkaXRvci5taW5pbWFwLmVuYWJsZWQiOiBmYWxzZSwNCiAgImVkaXRvci5zdGlja3lTY3JvbGwuZW5hYmxlZCI6IGZhbHNlLA0KICAiZWRpdG9yLmNvZGVMZW5zIjogZmFsc2UsDQogICJicmVhZGNydW1icy5lbmFibGVkIjogZmFsc2UsDQogICJzZWFyY2guZXhjbHVkZSI6IHsNCiAgICAiKiovKi5leGUiOiB0cnVlLA0KICAgICIqKi8uY3BoIjogdHJ1ZQ0KICB9LA0KICAiZmlsZXMud2F0Y2hlckV4Y2x1ZGUiOiB7DQogICAgIioqLyouZXhlIjogdHJ1ZQ0KICB9DQp9DQo='
    'workspace/.vscode/tasks.json' = 'ew0KICAidmVyc2lvbiI6ICIyLjAuMCIsDQogICJ0YXNrcyI6IFsNCiAgICB7DQogICAgICAibGFiZWwiOiAiQysrOiBjb21waWxlIiwNCiAgICAgICJ0eXBlIjogInNoZWxsIiwNCiAgICAgICJjb21tYW5kIjogIlwiJHtlbnY6T0xZX0dYWH1cIiAtc3RkPWMrKzE3IC1PMiBcIiR7ZmlsZX1cIiAtbyBcIiR7ZmlsZURpcm5hbWV9XFwke2ZpbGVCYXNlbmFtZU5vRXh0ZW5zaW9ufS5leGVcIiIsDQogICAgICAib3B0aW9ucyI6IHsNCiAgICAgICAgImN3ZCI6ICIke2ZpbGVEaXJuYW1lfSIsDQogICAgICAgICJzaGVsbCI6IHsNCiAgICAgICAgICAiZXhlY3V0YWJsZSI6ICIke2VudjpDb21TcGVjfSIsDQogICAgICAgICAgImFyZ3MiOiBbDQogICAgICAgICAgICAiL2QiLA0KICAgICAgICAgICAgIi9zIiwNCiAgICAgICAgICAgICIvYyINCiAgICAgICAgICBdDQogICAgICAgIH0NCiAgICAgIH0sDQogICAgICAicHJvYmxlbU1hdGNoZXIiOiBbDQogICAgICAgICIkZ2NjIg0KICAgICAgXSwNCiAgICAgICJwcmVzZW50YXRpb24iOiB7DQogICAgICAgICJyZXZlYWwiOiAiYWx3YXlzIiwNCiAgICAgICAgImZvY3VzIjogdHJ1ZSwNCiAgICAgICAgInBhbmVsIjogInNoYXJlZCIsDQogICAgICAgICJjbGVhciI6IHRydWUNCiAgICAgIH0sDQogICAgICAicnVuT3B0aW9ucyI6IHsNCiAgICAgICAgImluc3RhbmNlTGltaXQiOiAxDQogICAgICB9LA0KICAgICAgImdyb3VwIjogew0KICAgICAgICAia2luZCI6ICJidWlsZCIsDQogICAgICAgICJpc0RlZmF1bHQiOiB0cnVlDQogICAgICB9DQogICAgfSwNCiAgICB7DQogICAgICAibGFiZWwiOiAiQysrOiBjb21waWxlIGFuZCBydW4iLA0KICAgICAgInR5cGUiOiAic2hlbGwiLA0KICAgICAgImNvbW1hbmQiOiAiXCIke2VudjpPTFlfR1hYfVwiIC1zdGQ9YysrMTcgLU8yIFwiJHtmaWxlfVwiIC1vIFwiJHtmaWxlRGlybmFtZX1cXCR7ZmlsZUJhc2VuYW1lTm9FeHRlbnNpb259LmV4ZVwiICYmIFwiJHtmaWxlRGlybmFtZX1cXCR7ZmlsZUJhc2VuYW1lTm9FeHRlbnNpb259LmV4ZVwiIiwNCiAgICAgICJvcHRpb25zIjogew0KICAgICAgICAiY3dkIjogIiR7ZmlsZURpcm5hbWV9IiwNCiAgICAgICAgInNoZWxsIjogew0KICAgICAgICAgICJleGVjdXRhYmxlIjogIiR7ZW52OkNvbVNwZWN9IiwNCiAgICAgICAgICAiYXJncyI6IFsNCiAgICAgICAgICAgICIvZCIsDQogICAgICAgICAgICAiL3MiLA0KICAgICAgICAgICAgIi9jIg0KICAgICAgICAgIF0NCiAgICAgICAgfQ0KICAgICAgfSwNCiAgICAgICJwcm9ibGVtTWF0Y2hlciI6IFsNCiAgICAgICAgIiRnY2MiDQogICAgICBdLA0KICAgICAgInByZXNlbnRhdGlvbiI6IHsNCiAgICAgICAgInJldmVhbCI6ICJhbHdheXMiLA0KICAgICAgICAiZm9jdXMiOiB0cnVlLA0KICAgICAgICAicGFuZWwiOiAic2hhcmVkIiwNCiAgICAgICAgImNsZWFyIjogdHJ1ZQ0KICAgICAgfSwNCiAgICAgICJydW5PcHRpb25zIjogew0KICAgICAgICAiaW5zdGFuY2VMaW1pdCI6IDENCiAgICAgIH0NCiAgICB9LA0KICAgIHsNCiAgICAgICJsYWJlbCI6ICJQeXRob246IHJ1biIsDQogICAgICAidHlwZSI6ICJzaGVsbCIsDQogICAgICAiY29tbWFuZCI6ICJcIiR7ZW52Ok9MWV9QWVRIT059XCIgLXUgXCIke2ZpbGV9XCIiLA0KICAgICAgIm9wdGlvbnMiOiB7DQogICAgICAgICJjd2QiOiAiJHtmaWxlRGlybmFtZX0iLA0KICAgICAgICAic2hlbGwiOiB7DQogICAgICAgICAgImV4ZWN1dGFibGUiOiAiJHtlbnY6Q29tU3BlY30iLA0KICAgICAgICAgICJhcmdzIjogWw0KICAgICAgICAgICAgIi9kIiwNCiAgICAgICAgICAgICIvcyIsDQogICAgICAgICAgICAiL2MiDQogICAgICAgICAgXQ0KICAgICAgICB9DQogICAgICB9LA0KICAgICAgInByb2JsZW1NYXRjaGVyIjogW10sDQogICAgICAicHJlc2VudGF0aW9uIjogew0KICAgICAgICAicmV2ZWFsIjogImFsd2F5cyIsDQogICAgICAgICJmb2N1cyI6IHRydWUsDQogICAgICAgICJwYW5lbCI6ICJzaGFyZWQiLA0KICAgICAgICAiY2xlYXIiOiB0cnVlDQogICAgICB9LA0KICAgICAgInJ1bk9wdGlvbnMiOiB7DQogICAgICAgICJpbnN0YW5jZUxpbWl0IjogMQ0KICAgICAgfQ0KICAgIH0NCiAgXQ0KfQ0K'
    'settings/settings.json' = 'ewogICJ0ZWxlbWV0cnkudGVsZW1ldHJ5TGV2ZWwiOiAib2ZmIiwKICAidXBkYXRlLm1vZGUiOiAibm9uZSIsCiAgImV4dGVuc2lvbnMuYXV0b1VwZGF0ZSI6IGZhbHNlLAogICJleHRlbnNpb25zLmF1dG9DaGVja1VwZGF0ZXMiOiBmYWxzZSwKICAiZXh0ZW5zaW9ucy5pZ25vcmVSZWNvbW1lbmRhdGlvbnMiOiB0cnVlLAogICJ3b3JrYmVuY2guc3RhcnR1cEVkaXRvciI6ICJub25lIiwKICAid29ya2JlbmNoLmVuYWJsZUV4cGVyaW1lbnRzIjogZmFsc2UsCiAgImdpdC5lbmFibGVkIjogdHJ1ZSwKICAiY2hhdC5kaXNhYmxlQUlGZWF0dXJlcyI6IHRydWUsCiAgInNlY3VyaXR5LndvcmtzcGFjZS50cnVzdC5lbmFibGVkIjogdHJ1ZQp9Cg=='
    'settings/keybindings.json' = 'Ww0KICB7DQogICAgImtleSI6ICJjdHJsK3NoaWZ0K2IiLA0KICAgICJjb21tYW5kIjogIndvcmtiZW5jaC5hY3Rpb24udGFza3MucnVuVGFzayIsDQogICAgImFyZ3MiOiAiQysrOiBjb21waWxlIiwNCiAgICAid2hlbiI6ICJlZGl0b3JMYW5nSWQgPT0gY3BwIg0KICB9LA0KICB7DQogICAgImtleSI6ICJmNiIsDQogICAgImNvbW1hbmQiOiAid29ya2JlbmNoLmFjdGlvbi50YXNrcy5ydW5UYXNrIiwNCiAgICAiYXJncyI6ICJDKys6IGNvbXBpbGUgYW5kIHJ1biIsDQogICAgIndoZW4iOiAiZWRpdG9yTGFuZ0lkID09IGNwcCINCiAgfSwNCiAgew0KICAgICJrZXkiOiAiZjYiLA0KICAgICJjb21tYW5kIjogIndvcmtiZW5jaC5hY3Rpb24udGFza3MucnVuVGFzayIsDQogICAgImFyZ3MiOiAiUHl0aG9uOiBydW4iLA0KICAgICJ3aGVuIjogImVkaXRvckxhbmdJZCA9PSBweXRob24iDQogIH0sDQogIHsNCiAgICAia2V5IjogImN0cmwrYWx0K2IiLA0KICAgICJjb21tYW5kIjogImNwaC5ydW5UZXN0Q2FzZXMiLA0KICAgICJ3aGVuIjogImVkaXRvckxhbmdJZCA9PSBjcHAgfHwgZWRpdG9yTGFuZ0lkID09IHB5dGhvbiINCiAgfSwNCiAgew0KICAgICJrZXkiOiAiY3RybCthbHQrbiIsDQogICAgImNvbW1hbmQiOiAiY29kZS1ydW5uZXIucnVuIiwNCiAgICAid2hlbiI6ICJlZGl0b3JMYW5nSWQgPT0gY3BwIHx8IGVkaXRvckxhbmdJZCA9PSBweXRob24iDQogIH0NCl0NCg=='
}
foreach ($name in $defaults.Keys) {
    $target = Join-Path $root $name
    if (-not (Test-Path -LiteralPath $target)) {
        New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($target)) -Force | Out-Null
        [IO.File]::WriteAllBytes($target, [Convert]::FromBase64String($defaults[$name]))
    }
}
$assets = @'
[{"file":"installers/Python-amd64.zip","url":"https://www.python.org/ftp/python/3.15.2/python-3.15.2-embed-amd64.zip","sha256":"d012f3aa29cf07436dae8aea1fec0fd195c2612a0b059b1f915ae0afb9ad1f62","publisher_hash_checked":false},{"file":"installers/MinGW-w64-x64.zip","url":"https://github.com/brechtsanders/winlibs_mingw/releases/download/16.2.0posix-23.1.3-14.0.0-ucrt-r3/winlibs-x86_64-posix-seh-gcc-16.2.0-mingw-w64ucrt-14.0.0-r3.zip","sha256":"3c69305081e4a647144339a936244fcf7d3d9e558319e1ad7be2cd2886d4b6a1","publisher_hash_checked":true},{"file":"installers/VSCode-win32-x64.zip","url":"https://vscode.download.prss.microsoft.com/dbazure/download/stable/661626d0e72f97806550790a98fb87116c9db825/VSCode-win32-x64-1.148.0.zip","sha256":"56ee0e1f9bd36c55c84bfc435971c9a95802a80197f7cc13c009bf686187abc7","publisher_hash_checked":true},{"file":"vsix/ms-vscode.cpptools-1.35.6.vsix","url":"https://ms-vscode.gallerycdn.vsassets.io/extensions/ms-vscode/cpptools/1.35.6/1793648784250/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"5821e3d884792f02ba0da1ffb198770d241e82a441ccf364a043b6fbad8c80eb","publisher_hash_checked":true},{"file":"vsix/ms-python.python-2026.10.0.vsix","url":"https://ms-python.gallerycdn.vsassets.io/extensions/ms-python/python/2026.10.0/1792013847058/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"ab1c1bf0f5ab273118ca3218e62934a4030203cce2e4b24bb86f0f416de05768","publisher_hash_checked":true},{"file":"vsix/formulahendry.code-runner-0.12.2.vsix","url":"https://formulahendry.gallerycdn.vsassets.io/extensions/formulahendry/code-runner/0.12.2/1712309175692/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"4c8e4aea7dd07c9c20173e71869759fb2ce2f55b9819c4b374172467af03b144","publisher_hash_checked":true},{"file":"vsix/DivyanshuAgrawal.competitive-programming-helper-2026.11.1795106943.vsix","url":"https://DivyanshuAgrawal.gallerycdn.vsassets.io/extensions/divyanshuagrawal/competitive-programming-helper/2026.11.1795106943/1795106970599/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"97c082940fc57fdc6d1899ce178c325fcd051788159676e5c099cb2e3e1a1072","publisher_hash_checked":true},{"file":"vsix/ms-python.vscode-pylance-2026.4.1.vsix","url":"https://ms-python.gallerycdn.vsassets.io/extensions/ms-python/vscode-pylance/2026.4.1/1790193667864/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"3e6c9d0ba0c6680e6ef28d1af5c6e13844e39a871e5404cbfaaaedb5cd0d8cfb","publisher_hash_checked":true},{"file":"vsix/ms-python.debugpy-2026.6.0.vsix","url":"https://ms-python.gallerycdn.vsassets.io/extensions/ms-python/debugpy/2026.6.0/1777574601242/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"f38c4fd6fe801274c0be4df5d3451607bca4d839aaebf66022aa0a6481f7686e","publisher_hash_checked":true},{"file":"vsix/ms-python.vscode-python-envs-1.44.0.vsix","url":"https://ms-python.gallerycdn.vsassets.io/extensions/ms-python/vscode-python-envs/1.44.0/1794865179791/Microsoft.VisualStudio.Services.VSIXPackage","sha256":"b656e82bf9db409144ba65e52e0c6dba58743a9010d6fbe97b717357d5751564","publisher_hash_checked":true},{"file":"installers/MinGit-x64.zip","url":"https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.1/MinGit-2.56.1-64-bit.zip","sha256":"4a92850b6e917da4fd010669b614b55dccf5b0ec333a534cc4be4700dfefdafd","publisher_hash_checked":true}]
'@ | ConvertFrom-Json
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
