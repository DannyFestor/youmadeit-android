import dev.detekt.gradle.Detekt
import dev.detekt.gradle.extensions.DetektExtension
import dev.detekt.gradle.extensions.FailOnSeverity
import org.jetbrains.kotlin.gradle.tasks.KotlinCompilationTask

plugins {
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.kotlin.compose) apply false
    alias(libs.plugins.kotlin.jvm) apply false
    alias(libs.plugins.detekt) apply false
    alias(libs.plugins.spotless)
}

val editorConfigAsConfigurationInput =
    providers.fileContents(layout.projectDirectory.file(".editorconfig")).asText.get()

spotless {
    kotlin {
        target("**/*.kt")
        targetExclude("**/build/**", "**/generated/**")
        ktlint(libs.versions.ktlint.get())
    }
    kotlinGradle {
        target("**/*.gradle.kts")
        targetExclude("**/build/**")
        ktlint(libs.versions.ktlint.get())
    }
}

subprojects {
    apply(
        plugin =
            rootProject.libs.plugins.detekt
                .get()
                .pluginId,
    )

    extensions.configure<DetektExtension> {
        buildUponDefaultConfig = true
        allRules = true
        config.setFrom(rootProject.file("config/detekt/detekt.yml"))
        failOnSeverity.set(FailOnSeverity.Info)
    }

    dependencies {
        add("detektPlugins", rootProject.libs.compose.rules.detekt)
        add("detektPlugins", project(":detekt-rules"))
    }

    tasks.withType<Detekt>().configureEach {
        exclude("**/generated/**")
    }

    tasks.withType<KotlinCompilationTask<*>>().configureEach {
        compilerOptions {
            allWarningsAsErrors.set(true)
            extraWarnings.set(true)
        }
    }
}
