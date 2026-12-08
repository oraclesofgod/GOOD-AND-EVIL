plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.elohims.goodandevil.updater"
    compileSdk = 35
    defaultConfig {
        minSdk = 24
        manifestPlaceholders["godotPluginName"] = "GoodAndEvilInstaller"
        manifestPlaceholders["godotPluginPackageName"] = "com.elohims.goodandevil.updater"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    buildFeatures { buildConfig = true }
}
dependencies {
    implementation("org.godotengine:godot:4.4.1.stable")
    implementation("androidx.core:core:1.15.0")
}
tasks.register<Copy>("copyDebugAar") {
    dependsOn("assembleDebug")
    from(layout.buildDirectory.file("outputs/aar/plugin-debug.aar"))
    into(layout.projectDirectory.dir("../../game/addons/GoodAndEvilInstaller/bin/debug"))
    rename { "GoodAndEvilInstaller-debug.aar" }
}
tasks.register<Copy>("copyReleaseAar") {
    dependsOn("assembleRelease")
    from(layout.buildDirectory.file("outputs/aar/plugin-release.aar"))
    into(layout.projectDirectory.dir("../../game/addons/GoodAndEvilInstaller/bin/release"))
    rename { "GoodAndEvilInstaller-release.aar" }
}
tasks.register("copyPluginAars") {
    dependsOn("copyDebugAar", "copyReleaseAar")
}
