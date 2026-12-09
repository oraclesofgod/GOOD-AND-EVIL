pluginManagement {
    repositories {
        google()
        // Google-hosted mirror avoids Maven Central HTTP 429 throttling on hosted runners.
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        // Keep the same Central mirror for transitive Android Gradle Plugin dependencies.
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
        mavenCentral()
    }
}
rootProject.name = "GoodAndEvilAndroidUpdater"
include(":plugin")
