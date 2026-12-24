import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The Google Maps key (the Pickup Supervisor's trip map): MAPS_API_KEY in
// android/local.properties, which git ignores, so the key is never committed.
val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// TEMPORARY, for developers: each release build gets the next build number,
// so the profile screen ("Build 27") shows which build is on the device. The
// counter is ../build_number.txt (shared with the iOS build, see
// tool/ios_next_build_number.sh); the number after "+" in pubspec.yaml is the
// lowest it will use. It is raised only by a release build
// (`flutter build apk` runs assembleRelease, `flutter build appbundle` runs
// bundleRelease; 24 Dec 2026). `flutter run`, debug builds and an IDE sync
// keep the current number. To stop it, set versionCode back to
// flutter.versionCode below.
val buildNumberFile = rootProject.file("../build_number.txt")
val isAppBuild = gradle.startParameter.taskNames.any { name ->
    val task = name.substringAfterLast(':')
    task == "assembleRelease" || task == "bundleRelease"
}

fun devBuildNumber(base: Int): Int {
    val current = buildNumberFile.takeIf { it.exists() }
        ?.readText()?.filter { it.isDigit() }?.toIntOrNull() ?: 0
    if (!isAppBuild) return maxOf(current, base)
    val next = maxOf(current, base) + 1
    buildNumberFile.writeText("$next\n")
    logger.lifecycle("Build number: $next")
    return next
}

android {
    namespace = "com.example.eerl_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.eerl_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = devBuildNumber(flutter.versionCode)
        versionName = flutter.versionName
        manifestPlaceholders["mapsApiKey"] = localProperties.getProperty("MAPS_API_KEY", "")
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
