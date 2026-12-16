import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

fun readSigningProperty(propertyKey: String, envKey: String): String {
    val fromProps = keystoreProperties.getProperty(propertyKey)?.trim()
    if (!fromProps.isNullOrEmpty()) {
        return fromProps
    }
    return System.getenv(envKey)?.trim().orEmpty()
}

val releaseStoreFilePath = readSigningProperty("storeFile", "ANDROID_KEYSTORE_PATH")
val releaseStorePassword = readSigningProperty("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val releaseKeyAlias = readSigningProperty("keyAlias", "ANDROID_KEY_ALIAS")
val releaseKeyPassword = readSigningProperty("keyPassword", "ANDROID_KEY_PASSWORD")

val releaseStoreFile = if (releaseStoreFilePath.isNotEmpty()) {
    val candidate = file(releaseStoreFilePath)
    if (candidate.exists()) candidate else rootProject.file(releaseStoreFilePath)
} else {
    null
}

val missingSigningFields = buildList {
    if (releaseStoreFilePath.isEmpty()) {
        add("storeFile / ANDROID_KEYSTORE_PATH")
    } else if (releaseStoreFile == null || !releaseStoreFile.exists()) {
        add("storeFile dosyası bulunamadı")
    }
    if (releaseStorePassword.isEmpty()) add("storePassword / ANDROID_KEYSTORE_PASSWORD")
    if (releaseKeyAlias.isEmpty()) add("keyAlias / ANDROID_KEY_ALIAS")
    if (releaseKeyPassword.isEmpty()) add("keyPassword / ANDROID_KEY_PASSWORD")
}

val hasReleaseSigning = missingSigningFields.isEmpty()

val requireReleaseSigning =
    project.findProperty("requireReleaseSigning")?.toString()?.equals("true", ignoreCase = true) == true ||
        System.getenv("REQUIRE_RELEASE_SIGNING")?.equals("true", ignoreCase = true) == true

android {
    namespace = "tr.edu.yyu.yyu_teknoloji_mobil"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "tr.edu.yyu.yyu_teknoloji_mobil"
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appName"] = "YYÜ Teknoloji (Dev)"
        }
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            manifestPlaceholders["appName"] = "YYÜ Teknoloji (Staging)"
        }
        create("prod") {
            dimension = "environment"
            manifestPlaceholders["appName"] = "YYÜ Teknoloji"
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            } else if (requireReleaseSigning) {
                throw GradleException(
                    "Release imzalama yapılandırması eksik (${missingSigningFields.joinToString(", ")}). " +
                        "Yerelde android/key.properties.example dosyasını android/key.properties olarak kopyalayıp doldurun " +
                        "veya CI ortamında ANDROID_KEYSTORE_* secret'larını tanımlayın. " +
                        "Rehber: docs/FIREBASE-FCM-VE-APK-DAGITIM.md",
                )
            } else {
                // Yalnızca dahili test APK derlemeleri için debug imzasına düşer;
                // production dağıtımlarında -PrequireReleaseSigning=true kullanın.
                signingConfig = signingConfigs.getByName("debug")
            }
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

// google-services.json yalnızca yerel/CI ortamında mevcutsa Google Services
// eklentisi uygulanır; gizli dosyası olmayan geliştirici veya PR build'leri kırılmaz.
val hasGoogleServicesConfig = listOf(
    file("google-services.json"),
    file("src/dev/google-services.json"),
    file("src/staging/google-services.json"),
    file("src/prod/google-services.json"),
).any { it.exists() }

if (hasGoogleServicesConfig) {
    apply(plugin = "com.google.gms.google-services")
}
