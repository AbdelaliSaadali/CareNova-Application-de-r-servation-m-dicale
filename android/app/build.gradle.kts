import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.carenova.carenova"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.carenova.carenova"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

val envFile = File(project.rootDir, "../.env")
var apiKeyFromEnv = ""
if (envFile.exists()) {
    val env = Properties()
    env.load(envFile.inputStream())
    apiKeyFromEnv = env.getProperty("API_KEY") ?: ""
}

// Automatically update google-services.json at build time from the .env key
tasks.register("injectFirebaseApiKey") {
    doLast {
        val jsonFile = file("google-services.json")
        if (jsonFile.exists() && apiKeyFromEnv.isNotEmpty()) {
            val content = jsonFile.readText()
            val updatedContent = content.replace(
                Regex("\"current_key\":\\s*\"[^\"]*\""),
                "\"current_key\": \"$apiKeyFromEnv\""
            )
            jsonFile.writeText(updatedContent)
        }
    }
}

tasks.configureEach {
    if (name.startsWith("process") && name.endsWith("GoogleServices")) {
        dependsOn("injectFirebaseApiKey")
    }
}

