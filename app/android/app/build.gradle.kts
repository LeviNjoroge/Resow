plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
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

    buildTypes {
        release {
            // NOT READY FOR GOOGLE PLAY. This signs with the debug key so that
            // a release build can be tried on a phone. Before publishing, make
            // an upload key, keep it out of Git with a safe copy elsewhere, and
            // read it here from key.properties. An app signed with a different
            // key cannot update this one, so testers would have to uninstall
            // and lose their records: switch before anyone enters real people.
            signingConfig = signingConfigs.getByName("debug")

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
