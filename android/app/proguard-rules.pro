# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Dart JNI / sqlite3_flutter_libs native bindings
-keep class com.github.dart_lang.jni.** { *; }
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }
-keepclasseswithmembers class * {
    native <methods>;
}

# Flutter Play Core deferred components (unused unless deferred components configured)
-dontwarn com.google.android.play.core.**

# OkHttp / Supabase / Kotlin reflection warnings (optional network stack)
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**
-dontwarn io.ktor.**
-dontwarn kotlinx.coroutines.**
