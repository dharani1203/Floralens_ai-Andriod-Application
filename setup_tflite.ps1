# FloraLens AI - TFLite Setup Script
$tfVersion = "v2.14.0"
$archs = @("arm64-v8a", "armeabi-v7a", "x86_64", "x86")
$jniBase = "android\app\src\main\jniLibs"

foreach ($arch in $archs) {
    $dir = "$jniBase\$arch"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $soPath = "$dir\libtensorflowlite_c.so"
    $url = "https://github.com/tensorflow/tensorflow/releases/download/$tfVersion/libtensorflowlite_c-android-$arch.so"

    Write-Host "[DOWNLOAD] $arch ..." -ForegroundColor Yellow
    try {
        $webClient = New-Object System.Net.WebClient
        $webClient.DownloadFile($url, (Resolve-Path $jniBase).Path + "\$arch\libtensorflowlite_c.so")
        Write-Host "  [OK] Downloaded to $soPath" -ForegroundColor Green
    } catch {
        Write-Host "  [FAIL] $($_.Exception.Message)" -ForegroundColor Red
    }
}
Write-Host "Setup complete! Now run: flutter run" -ForegroundColor Green