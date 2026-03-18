param(
    [Parameter(Mandatory = $true)]
    [string]$FirebaseProjectId,

    [string]$Platforms = "android,ios",
    [string]$AndroidPackageName = "com.example.loginfire2",
    [string]$IosBundleId = "com.example.loginfire2",

    [switch]$SkipFirebaseLogin,
    [switch]$AddAuthPackage
)

$ErrorActionPreference = "Stop"

function Test-CommandExists {
    param([Parameter(Mandatory = $true)][string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Ensure-Command {
    param([Parameter(Mandatory = $true)][string]$Name)
    if (-not (Test-CommandExists -Name $Name)) {
        throw "No se encontro el comando '$Name'. Instala la herramienta y vuelve a intentar."
    }
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Resolve-Path (Join-Path $scriptDir "..")

Push-Location $projectRoot
try {
    Ensure-Command -Name "flutter"
    Ensure-Command -Name "dart"
    Ensure-Command -Name "npm"

    if (-not (Test-CommandExists -Name "firebase")) {
        Write-Host "Instalando firebase-tools..."
        npm install -g firebase-tools
    }

    if (-not (Test-CommandExists -Name "flutterfire")) {
        Write-Host "Instalando flutterfire_cli..."
        dart pub global activate flutterfire_cli
    }

    $pubCacheBin = Join-Path $env:USERPROFILE "AppData\Local\Pub\Cache\bin"
    if (Test-Path $pubCacheBin) {
        if (-not ($env:Path -split ";" | Where-Object { $_ -eq $pubCacheBin })) {
            $env:Path = "$pubCacheBin;$env:Path"
        }
    }

    if (-not $SkipFirebaseLogin) {
        Write-Host "Iniciando sesion de Firebase (puede abrir navegador)..."
        firebase login
    }

    Write-Host "Actualizando dependencias base..."
    flutter pub get
    flutter pub add firebase_core

    if ($AddAuthPackage) {
        flutter pub add firebase_auth
    }

    Write-Host "Ejecutando flutterfire configure en modo automatico..."
    flutterfire configure `
        --project=$FirebaseProjectId `
        --platforms=$Platforms `
        --android-package-name=$AndroidPackageName `
        --ios-bundle-id=$IosBundleId `
        --yes

    Write-Host "Listo. Se genero lib/firebase_options.dart"
    Write-Host "Siguiente paso en codigo: inicializar Firebase con Firebase.initializeApp(...)"
}
finally {
    Pop-Location
}
