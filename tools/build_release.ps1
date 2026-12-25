param(
    [switch]$SkipTests
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'app'
$flutter = Join-Path $root 'tools\flutter\bin\flutter.bat'
$release = Join-Path $root 'release'
$gradleHome = Join-Path $root 'tools\gradle-home'

$env:FLUTTER_STORAGE_BASE_URL = 'https://storage.flutter-io.cn'
$env:PUB_HOSTED_URL = 'https://pub.flutter-io.cn'
$env:Path = (Join-Path $root 'tools\bin') + ';' + $env:Path
$env:GRADLE_USER_HOME = $gradleHome

New-Item -ItemType Directory -Force -Path $release | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $gradleHome 'init.d') | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'tools\gradle-init.gradle') `
    -Destination (Join-Path $gradleHome 'init.d\mirrors.gradle') -Force

Push-Location $app
try {
    & $flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
    & $flutter analyze --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'flutter analyze failed' }
    if (-not $SkipTests) {
        & $flutter test --no-pub
        if ($LASTEXITCODE -ne 0) { throw 'flutter test failed' }
    }

    & $flutter build windows --release
    if ($LASTEXITCODE -ne 0) { throw 'flutter build windows failed' }
    $winOut = Join-Path $app 'build\windows\x64\runner\Release'
    if (-not (Test-Path (Join-Path $winOut 'data\flutter_assets\assets\content\curriculum.json'))) {
        throw 'Windows bundle is missing its Flutter assets'
    }
    $winZip = Join-Path $release 'KotobaPath-Windows-x64.zip'
    if (Test-Path $winZip) { Remove-Item -LiteralPath $winZip -Force }
    Compress-Archive -Path (Join-Path $winOut '*') -DestinationPath $winZip -CompressionLevel Optimal

    & $flutter build apk --release
    if ($LASTEXITCODE -ne 0) { throw 'flutter build apk failed' }
    $apkSrc = Join-Path $app 'build\app\outputs\flutter-apk\app-release.apk'
    if (-not (Test-Path $apkSrc)) { throw 'APK output not found' }
    $apkDst = Join-Path $release 'KotobaPath-Android.apk'
    Copy-Item -LiteralPath $apkSrc -Destination $apkDst -Force
} finally {
    Pop-Location
}

$files = @('KotobaPath-Windows-x64.zip', 'KotobaPath-Android.apk') | ForEach-Object {
    Join-Path $release $_
}
$lines = foreach ($f in $files) {
    if (Test-Path $f) {
        $hash = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower()
        "$hash  $([IO.Path]::GetFileName($f))"
    }
}
$lines | Set-Content -Encoding UTF8 (Join-Path $release 'SHA256SUMS.txt')
$lines
