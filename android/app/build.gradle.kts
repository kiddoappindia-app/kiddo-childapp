import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Release signing. Create `android/key.properties` (gitignored) from
// `key.properties.example` and point it at the shared KidDo keystore. Every
// published build MUST use the same key — Android refuses to install an update
// signed with a different key. Without `key.properties` the release build falls
// back to debug signing so local builds keep working.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // Must match the Kotlin source package (MainActivity) — the launcher
    // activity is declared relative (".MainActivity") in the manifest.
    namespace = "com.kiddo.child.kiddo_child"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Distinct applicationId so the child app installs alongside the parent app.
        applicationId = "kiddoapp.in.child"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                // TODO: create android/key.properties from key.properties.example
                // so release builds stop using the debug key.
                signingConfigs.getByName("debug")
            }
        }
    }

    // Release channels: the same codebase builds two installable apps.
    // NO versionNameSuffix on either flavor — both channels share the
    // pubspec version so the in-app updater compares them correctly.
    flavorDimensions += "channel"
    productFlavors {
        create("normal") {
            dimension = "channel"
            // The published channel; keeps the current package id and label.
            resValue("string", "app_name", "KidDo!")
        }
        create("beta") {
            dimension = "channel"
            // Side-by-side install (kiddoapp.in.child.beta) under its own name.
            applicationIdSuffix = ".beta"
            resValue("string", "app_name", "KidDo! Beta")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
