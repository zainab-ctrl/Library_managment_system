$ErrorActionPreference = "Stop"

Write-Host "Air University Library - Android/Firebase setup" -ForegroundColor Green
Write-Host "Project folder: $((Get-Location).Path)"

if (!(Test-Path "pubspec.yaml")) {
    throw "Run this script from the folder that contains pubspec.yaml."
}

flutter --version

# The supplied starter archive did not include native Android files.
if (!(Test-Path "android")) {
    flutter create --platforms=android --org com.example .
} elseif (!(Test-Path "android/app")) {
    throw "An incomplete android folder already exists. Rename it, then run this script again."
}

New-Item -ItemType Directory -Force -Path "android/app" | Out-Null
if (!(Test-Path "firebase-config/google-services.json")) {
    throw "Missing firebase-config/google-services.json."
}
Copy-Item "firebase-config/google-services.json" "android/app/google-services.json" -Force

Write-Host ""
Write-Host "Android files generated and google-services.json copied." -ForegroundColor Green
Write-Host "Next run: dart pub global activate flutterfire_cli"
Write-Host "Then run: flutterfire configure"
Write-Host "Choose Firebase project: air-university-library-b5058"
Write-Host "Choose Android app: com.example.air_university_library"
Write-Host "Then run: flutter pub get; flutter run"
