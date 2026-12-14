param(
    [ValidateSet("arm64-v8a", "armeabi-v7a", "all")]
    [string]$Abi = "arm64-v8a",
    [string]$BuildRoot = "build",
    [string]$AndroidPlatform = "android-28",
    [string]$PreloaderRoot = $env:LEVI_PRELOADER_ROOT,
    [string]$NdkHome = "",
    [string]$Generator = "Ninja",
    [ValidateSet("Debug", "Release", "RelWithDebInfo", "MinSizeRel")]
    [string]$BuildType = "Release"
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = (Resolve-Path (Join-Path $scriptDir "..")).Path

function Get-PathId {
    param([string]$Path)

    $pathBytes = [System.Text.Encoding]::UTF8.GetBytes(
        [System.IO.Path]::GetFullPath($Path).ToLowerInvariant()
    )
    $pathHash = [System.Security.Cryptography.SHA256]::HashData($pathBytes)
    return [System.Convert]::ToHexString($pathHash).Substring(0, 12).ToLowerInvariant()
}

function Copy-DirectoryContents {
    param(
        [string]$Source,
        [string]$Destination
    )

    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    Get-ChildItem -LiteralPath $Source -Force |
        ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $Destination -Recurse -Force }
}

$asciiBridgeParent = ""
function Get-CMakeSourceRoot {
    if ($repoRoot -notmatch '[^\x00-\x7F]') {
        return $repoRoot
    }

    $script:asciiBridgeParent = Join-Path $env:LOCALAPPDATA "SimpleServerListAndroidBuild\$(Get-PathId $repoRoot)"
    $sourceMirror = Join-Path $script:asciiBridgeParent "source-copy"
    New-Item -ItemType Directory -Path $sourceMirror -Force | Out-Null

    foreach ($file in @("CMakeLists.txt", "manifest.json.in")) {
        Copy-Item -LiteralPath (Join-Path $repoRoot $file) -Destination $sourceMirror -Force
    }
    foreach ($dir in @("cmake", "config", "frontend", "src")) {
        Copy-DirectoryContents -Source (Join-Path $repoRoot $dir) -Destination (Join-Path $sourceMirror $dir)
    }
    return [System.IO.Path]::GetFullPath($sourceMirror)
}

$cmakeSourceRoot = Get-CMakeSourceRoot

function Resolve-ProjectPath {
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        return ""
    }
    if ([System.IO.Path]::IsPathRooted($Path)) {
        return [System.IO.Path]::GetFullPath($Path)
    }
    return [System.IO.Path]::GetFullPath((Join-Path $repoRoot $Path))
}

function Resolve-BuildDirectory {
    param([string]$Suffix)

    $base = Resolve-ProjectPath $BuildRoot
    $outputDir = "$base-$Suffix"
    if ([string]::IsNullOrWhiteSpace($asciiBridgeParent)) {
        return $outputDir
    }
    $buildId = Get-PathId $outputDir
    return Join-Path $asciiBridgeParent "build-$buildId"
}

function Resolve-PortableDependencyPath {
    param(
        [string]$Path,
        [string]$Name
    )

    if ([string]::IsNullOrWhiteSpace($Path) -or $Path -notmatch '[^\x00-\x7F]') {
        return $Path
    }
    $destination = Join-Path $asciiBridgeParent "$Name-$(Get-PathId $Path)"
    Copy-DirectoryContents -Source $Path -Destination $destination
    return $destination
}

function Invoke-CMakeConfigure {
    param(
        [string]$BuildDir,
        [string[]]$Arguments
    )

    $fresh = $false
    $cacheFile = Join-Path $BuildDir "CMakeCache.txt"
    if (Test-Path $cacheFile) {
        $cachedSource = Get-Content $cacheFile |
            Select-String '^CMAKE_HOME_DIRECTORY:INTERNAL=(.*)$' |
            Select-Object -First 1
        $cachedBuild = Get-Content $cacheFile |
            Select-String '^CMAKE_CACHEFILE_DIR:INTERNAL=(.*)$' |
            Select-Object -First 1

        $expectedSource = [System.IO.Path]::GetFullPath($cmakeSourceRoot)
        $expectedBuild = [System.IO.Path]::GetFullPath($BuildDir)
        if (-not $cachedSource -or -not $cachedBuild) {
            $fresh = $true
        } else {
            $sourcePath = [System.IO.Path]::GetFullPath($cachedSource.Matches[0].Groups[1].Value)
            $buildPath = [System.IO.Path]::GetFullPath($cachedBuild.Matches[0].Groups[1].Value)
            $fresh = -not $sourcePath.Equals($expectedSource, [System.StringComparison]::OrdinalIgnoreCase) -or
                     -not $buildPath.Equals($expectedBuild, [System.StringComparison]::OrdinalIgnoreCase)
        }
    }

    $cmakeArgs = @()
    if ($fresh) {
        Write-Host "Refreshing relocated CMake cache: $BuildDir"
        $depsDir = Join-Path $BuildDir "_deps"
        if (Test-Path $depsDir) {
            Get-ChildItem -LiteralPath $depsDir -Directory -Filter "*-subbuild" |
                ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force }
        }
        $cmakeArgs += "--fresh"
    }
    $cmakeArgs += @("-S", $cmakeSourceRoot, "-B", $BuildDir, "-G", $Generator)
    $cmakeArgs += $Arguments
    & cmake @cmakeArgs
    if ($LASTEXITCODE -ne 0) {
        throw "CMake configure failed for $BuildDir (exit code $LASTEXITCODE)."
    }
}

function Invoke-CMakeBuild {
    param(
        [string]$BuildDir,
        [string]$Target
    )

    & cmake --build $BuildDir --target $Target
    if ($LASTEXITCODE -ne 0) {
        throw "CMake build failed for $BuildDir (exit code $LASTEXITCODE)."
    }
}

function Resolve-NdkHome {
    if (-not [string]::IsNullOrWhiteSpace($NdkHome) -and (Test-Path $NdkHome)) {
        return (Resolve-Path $NdkHome).Path
    }

    if (-not [string]::IsNullOrWhiteSpace($env:ANDROID_HOME)) {
        $preferredNdk = Join-Path $env:ANDROID_HOME "ndk/28.2.13676358"
        if (Test-Path $preferredNdk) {
            return (Resolve-Path $preferredNdk).Path
        }

        $ndkRoot = Join-Path $env:ANDROID_HOME "ndk"
        if (Test-Path $ndkRoot) {
            $candidate = Get-ChildItem -Path $ndkRoot -Directory |
                Sort-Object Name -Descending |
                Select-Object -First 1
            if ($candidate) {
                return $candidate.FullName
            }
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($env:ANDROID_NDK_HOME) -and (Test-Path $env:ANDROID_NDK_HOME)) {
        return (Resolve-Path $env:ANDROID_NDK_HOME).Path
    }

    throw "Android NDK not found. Set ANDROID_NDK_HOME or ANDROID_HOME."
}

function Invoke-ModBuild {
    param([string]$TargetAbi)

    $ndkHome = Resolve-NdkHome
    $toolchain = Join-Path $ndkHome "build/cmake/android.toolchain.cmake"
    $buildDir = Resolve-BuildDirectory $TargetAbi
    $preloaderArgs = @()
    if (-not [string]::IsNullOrWhiteSpace($resolvedPreloaderRoot)) {
        $preloaderArgs += "-DLEVI_PRELOADER_ROOT=$resolvedPreloaderRoot"
    }

    $binDir = Join-Path $repoRoot "bin"
    $configureArgs = @(
        "-DCMAKE_TOOLCHAIN_FILE=$toolchain",
        "-DANDROID_ABI=$TargetAbi",
        "-DANDROID_PLATFORM=$AndroidPlatform",
        "-DANDROID_STL=c++_shared",
        "-DCMAKE_BUILD_TYPE=$BuildType",
        "-DSSL_BIN_DIR=$($binDir -replace '\\', '/')"
    ) + $preloaderArgs

    Invoke-CMakeConfigure -BuildDir $buildDir -Arguments $configureArgs
    Invoke-CMakeBuild -BuildDir $buildDir -Target "levi_package"
}

$resolvedPreloaderRoot = Resolve-ProjectPath $PreloaderRoot
if (-not [string]::IsNullOrWhiteSpace($resolvedPreloaderRoot)) {
    $resolvedPreloaderRoot = Resolve-PortableDependencyPath $resolvedPreloaderRoot "preloader"
}

if ($Abi -eq "all") {
    Invoke-ModBuild "arm64-v8a"
    Invoke-ModBuild "armeabi-v7a"
} else {
    Invoke-ModBuild $Abi
}
