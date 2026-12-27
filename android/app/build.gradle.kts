import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key lives outside the repository:
// ~/.shudian-signing/keystore.properties (storeFile, storePassword, keyAlias,
// keyPassword). Every version must be signed with it, or installed apps
// cannot update.
val signingFile = File(System.getProperty("user.home"), ".shudian-signing/keystore.properties")
val signingProps = Properties().apply {
    if (signingFile.exists()) signingFile.inputStream().use { load(it) }
}

android {
    namespace = "com.luizk.shudian"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.luizk.shudian"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // From pubspec.yaml (version: x.y.z+n), set by Versioner.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (signingFile.exists()) {
                storeFile = File(signingProps.getProperty("storeFile"))
                storePassword = signingProps.getProperty("storePassword")
                keyAlias = signingProps.getProperty("keyAlias")
                keyPassword = signingProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            if (signingFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

// Without the key a release build fails instead of producing an APK that
// could not update the installed app. Debug builds do not need it.
gradle.taskGraph.whenReady {
    val release = allTasks.any { it.name.contains("Release") }
    if (release && !signingFile.exists()) {
        throw GradleException("Falta ${signingFile.path}: la llave de firma de Shudian.")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // FileProvider, to hand downloaded updates to the system installer.
    implementation("androidx.core:core:1.13.1")
}

flutter {
    source = "../.."
}
