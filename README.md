# You Made It for Android

The Android client for You Made It.

## Setup

1. **JDK.** The repo pins its JDK (Temurin 21) in `.mise.toml`. With [mise](https://mise.jdx.dev) installed, run `mise trust && mise install` in the repo, and `java` resolves to the pinned version. The Android Gradle Plugin needs JDK 17 or newer, so the pin is supported ([AGP compatibility table](https://developer.android.com/build/releases/gradle-plugin#compatibility)).
2. **Android SDK.** Install Android Studio, or the command-line tools, and the platform `android-36.1` (the project's `compileSdk`). Point Gradle at the SDK with the `ANDROID_HOME` environment variable, or with `sdk.dir=<path>` in a `local.properties` file (git ignores it). Gradle can download a missing platform itself once the SDK licences are accepted: `sdkmanager --licenses`.
3. **Check.** `make check` runs every quality gate. `make help` lists the targets.

## Quality gates

`make check` runs every gate; CI runs the same command on every pull request that isn't a draft. With `AI_AGENT` set, each gate prints a summary line and its findings only; without it, the full output. The gates are in [`docs/agents/code-quality.md`](docs/agents/code-quality.md).

## Licence

The code is licensed under the [Apache License 2.0](LICENSE). The licence does not cover the You Made It name, logo or illustrations; they may not be used without permission.
