# Run Momentora on Android emulator (fixes JAVA_HOME for this session)
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"
Set-Location $PSScriptRoot
flutter run -d emulator-5556
