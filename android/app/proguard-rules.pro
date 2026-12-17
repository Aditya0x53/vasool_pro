# Flutter Play Store Split / Deferred Components optional classes
-dontwarn com.google.android.play.core.**

# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class androidx.annotation.NonNull { *; }
-keep class androidx.annotation.Nullable { *; }

# Keep notifications
-keep class androidx.core.app.NotificationCompat { *; }

# Keep Hive
-keep class * extends com.danscheidere.hivemodel.HiveModel { *; }
-keepclassmembers class * extends com.danscheidere.hivemodel.HiveModel { *; }

# Keep Riverpod
-keep class kotlinx.coroutines.** { *; }

# Keep generic types
-keepclassmembers,allowobfuscation class * {
    @com.google.gson.annotations.SerializedName <fields>;
}