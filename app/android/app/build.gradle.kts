import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The app's own signing key, kept out of Git. docs/decisions/0011-android-download.md says how it is made and kept.
val signing = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
// The file people download from the website: -P website=true
val forWebsite = project.hasProperty("website")
if (forWebsite && signing.isEmpty) {
    throw GradleException("The website's app must be signed with Resow's own key, and android/key.properties is missing.")
}
if (forWebsite && project.hasProperty("trial")) {
    throw GradleException("The trial has invented people in it. It is not for the website.")
}

android {
    namespace = "tech.lensor.resow"
    // Newer than Flutter asks for, because flutter_local_notifications needs it.
    // It changes nothing about which phones can install the app.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications uses newer date classes than old phones have.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Permanent. Google Play does not allow this to change.
        applicationId = "tech.lensor.resow"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "Resow"

        // The trial in dev/trial.dart lives next to the real app, with its own
        // records: flutter build apk -t dev/trial.dart -P trial=true
        if (project.hasProperty("trial")) {
            applicationIdSuffix = ".trial"
            manifestPlaceholders["appLabel"] = "Resow trial"
        }
    }

    signingConfigs {
        if (!signing.isEmpty) {
            create("resow") {
                storeFile = rootProject.file(signing.getProperty("storeFile"))
                storePassword = signing.getProperty("storePassword")
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("storePassword")
            }
        }
    }

    // Compressed, the website's one file is small enough to serve and to download on mobile data.
    packaging.jniLibs.useLegacyPackaging = forWebsite
    // Flutter puts no app in here for these processors, so a phone that chose this folder could not open Resow.
    if (forWebsite) packaging.jniLibs.excludes += "lib/x86_64/**"

    buildTypes {
        release {
            // Without the key, the build is signed with this computer's debug key: fine for trying on
            // your own phone, never for other people. Android refuses an update signed with a different
            // key, so they would have to uninstall and lose their records.
            val own = !signing.isEmpty && !project.hasProperty("trial")
            signingConfig = signingConfigs.getByName(if (own) "resow" else "debug")

            // Leave out code and pictures that nothing uses.
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
