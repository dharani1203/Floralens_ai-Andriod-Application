PLACE TFLITE NATIVE LIBRARIES HERE
===================================

After running "flutter pub get", run this command from your project root:

  dart run tflite_flutter:setup

If that fails, manually download and place these files:

arm64-v8a/libtensorflowlite_c.so
armeabi-v7a/libtensorflowlite_c.so
x86_64/libtensorflowlite_c.so
x86/libtensorflowlite_c.so

Download from:
https://github.com/tensorflow/tensorflow/releases/tag/v2.14.0

OR run the included download_tflite.ps1 PowerShell script.
