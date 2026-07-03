# Fix "Tag mismatch!" / corrupted Gradle or Kotlin-DSL metadata:
# Run from project root, then: flutter clean && flutter pub get && flutter run

$gradleUserHome = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { "$env:USERPROFILE\.gradle" }
$caches = Join-Path $gradleUserHome "caches"

# Remove Kotlin-DSL accessors (fixes "Could not read workspace metadata from ... metadata.bin")
$kotlinDsl = Join-Path $caches "8.12\kotlin-dsl"
if (Test-Path $kotlinDsl) {
    Write-Host "Removing Kotlin-DSL cache: $kotlinDsl"
    Remove-Item -Recurse -Force $kotlinDsl -ErrorAction SilentlyContinue
}

# Remove full caches (fixes "Tag mismatch!" and other corrupted JARs)
if (Test-Path $caches) {
    Write-Host "Removing Gradle caches at: $caches"
    Remove-Item -Recurse -Force $caches -ErrorAction SilentlyContinue
    Write-Host "Done. Run: flutter clean && flutter pub get && flutter run"
} else {
    Write-Host "No Gradle caches folder found at: $caches"
}
