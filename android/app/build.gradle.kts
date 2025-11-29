plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.kitab_ambaar"
    
    compileSdk = flutter.compileSdkVersion

    // ✅ Force the correct NDK version required by plugins (27.x)
    ndkVersion = "27.0.12077973"

    compileOptions {
        // ✅ Use Java 17 to avoid warnings and ensure compatibility
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        // ✅ Match Kotlin JVM target with Java 17
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // ✅ Make sure your app ID is unique
        applicationId = "com.example.kitab_ambaar"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Replace with your own release signing configuration
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    // ✅ Flutter module source directory
    source = "../.."
}
