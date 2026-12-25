param(
    [int]$PatchIncrement = 1,
    [switch]$NoGit
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$pubspecPath = Join-Path $root 'pubspec.yaml'

if (-not (Test-Path $pubspecPath)) {
    throw "pubspec.yaml was not found at $pubspecPath"
}

$lines = Get-Content -Path $pubspecPath
$versionUpdated = $false
$msixUpdated = $false
$major = 0
$minor = 0
$patch = 0
$build = 0
$newPatch = 0

for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]

    if ($line -match '^version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)\s*$') {
        $major = [int]$Matches[1]
        $minor = [int]$Matches[2]
        $patch = [int]$Matches[3]
        $build = [int]$Matches[4] + 1
        $newPatch = $patch + $PatchIncrement
        $newVersion = "$major.$minor.$newPatch+$build"
        $lines[$i] = "version: $newVersion"
        $versionUpdated = $true
    }
    elseif ($line -match '^  msix_version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\.([0-9]+)\s*$') {
        $newMsixVersion = "$major.$minor.$newPatch.$build"
        if (-not $versionUpdated) {
            $newMsixVersion = "$major.$minor.$($patch + $PatchIncrement).$build"
        }
        $lines[$i] = "  msix_version: $newMsixVersion"
        $msixUpdated = $true
    }
}

if (-not $versionUpdated) {
    throw "Could not find a Flutter version line in pubspec.yaml"
}

if (-not $msixUpdated) {
    $newMsixVersion = "$major.$minor.$newPatch.$build"
    $lines += "msix_config:"
    $lines += "  msix_version: $newMsixVersion"
}

Set-Content -Path $pubspecPath -Value ($lines -join [Environment]::NewLine)

# Keep the Dart-side copy of the version in step (shown in the Privacy Policy).
$metadataPath = Join-Path $root 'lib\app\app_metadata.dart'
if (Test-Path $metadataPath) {
    $metadata = Get-Content -Path $metadataPath -Raw
    $appVersionPattern = "(?m)^const\s+String\s+appVersion\s*=\s*'[^']*';"
    if ($metadata -notmatch $appVersionPattern) {
        throw "Could not find the appVersion constant in $metadataPath"
    }
    $updatedMetadata = [regex]::Replace(
        $metadata,
        'const\s+String\s+appVersion\s*=\s*''[^'']*'';',
        "const String appVersion = '$major.$minor.$newPatch';"
    )
    if ($updatedMetadata -notmatch 'const\s+String\s+appBuildNumber\s*=') {
        throw "Could not find the appBuildNumber constant in $metadataPath"
    }
    $updatedMetadata = [regex]::Replace(
        $updatedMetadata,
        'const\s+String\s+appBuildNumber\s*=\s*''[^'']*'';',
        "const String appBuildNumber = '$build';"
    )
    Set-Content -Path $metadataPath -Value $updatedMetadata -NoNewline
}

$androidPropsPath = Join-Path $root 'android/local.properties'
if (Test-Path $androidPropsPath) {
    $androidLines = Get-Content -Path $androidPropsPath
    $versionNameUpdated = $false
    $versionCodeUpdated = $false

    for ($i = 0; $i -lt $androidLines.Count; $i++) {
        if ($androidLines[$i] -match '^flutter.versionName=') {
            $androidLines[$i] = "flutter.versionName=$major.$minor.$newPatch"
            $versionNameUpdated = $true
        }
        elseif ($androidLines[$i] -match '^flutter.versionCode=') {
            $androidLines[$i] = "flutter.versionCode=$build"
            $versionCodeUpdated = $true
        }
    }

    if (-not $versionNameUpdated) {
        $androidLines += "flutter.versionName=$major.$minor.$newPatch"
    }

    if (-not $versionCodeUpdated) {
        $androidLines += "flutter.versionCode=$build"
    }

    Set-Content -Path $androidPropsPath -Value ($androidLines -join [Environment]::NewLine)
}

$androidVersionName = "$major.$minor.$newPatch"
$androidVersionCode = $build
$msixVersion = "$major.$minor.$newPatch.$build"

$readmePath = Join-Path $root 'README.md'
if (Test-Path $readmePath) {
    $readme = Get-Content -Path $readmePath -Raw
    # The README phrases this as "The current app version is `x.y.z+n`" and
    # "the Windows `msix_version` is `x.y.z.n`"; accept the optional "current"
    # and any msix_version wording so the audit stays in step after a bump.
    $readme = $readme -replace '(The (?:current )?app version is )`[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+`', "`$1``$major.$minor.$newPatch+$build``"
    $readme = $readme -replace '(msix_version` is )`[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+`', "`$1``$msixVersion``"
    $readme = $readme -replace 'follows the `[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+` form', "follows the ``$msixVersion`` form"
    Set-Content -Path $readmePath -Value $readme
}

Write-Host "Flutter version: $androidVersionName+$androidVersionCode"
Write-Host "Android versionName: $androidVersionName"
Write-Host "Android versionCode: $androidVersionCode"
Write-Host "MSIX version: $msixVersion"

if (-not $NoGit) {
    $gitRoot = git -C $root rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0 -and $gitRoot) {
        $gitStatus = git -C $root status --short
        if ($gitStatus) {
            git -C $root add pubspec.yaml android/local.properties lib/app/app_metadata.dart README.md
            if ($LASTEXITCODE -eq 0) {
                git -C $root commit -m "Bump app version to $major.$minor.$newPatch+$build" --no-verify
            }
        }
    }
}
