# Google ML Kit text recognition pulls in optional language recognizers
# (Chinese / Devanagari / Japanese / Korean) that aren't bundled. Keep the
# Latin recognizer and silence R8 about the unbundled optional modules.
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
