# You Made It for Android

The Android client for You Made It.

## Setup

1. **JDK.** The repo pins its JDK (Temurin 17) in `.mise.toml`. With [mise](https://mise.jdx.dev) installed, run `mise trust && mise install` in the repo, and `java` resolves to the pinned version. JDK 17 is the version the Android Gradle Plugin 9.5 lists as its minimum and default ([AGP compatibility table](https://developer.android.com/build/releases/gradle-plugin#compatibility)).
2. **Android SDK.** Install Android Studio, or the command-line tools, and the platform `android-37.1` (the project's `compileSdk`; the Compose libraries need API 37.1 or newer). Point Gradle at the SDK with the `ANDROID_HOME` environment variable, or with `sdk.dir=<path>` in a `local.properties` file (git ignores it). Gradle can download a missing platform itself once the SDK licences are accepted: `sdkmanager --licenses`.
3. **ktlint plugin for Android Studio.** The formatter is ktlint, and the editor should format with the repo's `.editorconfig` instead of its own code style.
   1. Install the [ktlint plugin](https://plugins.jetbrains.com/plugin/15057-ktlint): <kbd>Settings</kbd> > <kbd>Plugins</kbd> > <kbd>Marketplace</kbd>, search for "ktlint".
   2. Open <kbd>Settings</kbd> > <kbd>Tools</kbd> > <kbd>KtLint</kbd> and set the mode to "Distract free", so that ktlint formats automatically.
   3. Tick "on save" under the format options, so that saving a file runs ktlint.
   4. Set the ruleset version to the ktlint version in `gradle/libs.versions.toml` (`ktlint`).
4. **Check.** `make check` runs every quality gate, and `make format` fixes all formatting. `make help` lists the targets.

## Quality gates

`make check` runs every gate. The gates, CI and the `AI_AGENT` output mode are in [`docs/agents/code-quality.md`](docs/agents/code-quality.md).

## Licence

The code is licensed under the [Apache License 2.0](LICENSE). The licence does not cover the You Made It name, logo or illustrations; they may not be used without permission.
