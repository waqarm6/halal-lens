# The google_mlkit_text_recognition plugin exposes one TextRecognizer that
# references the optional MLKit text recognisers for other scripts (Chinese,
# Devanagari, Japanese, Korean). Those artefacts are not on the classpath
# because the app is English-only, so R8 must not fail on the missing classes.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Keep the MLKit text recognition classes the plugin reaches through reflection.
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.common.** { *; }
