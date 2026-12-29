# Code quality standard

The checkable standard for the Android client, from the Code quality gates map (#1). It enforces the cross-repo rubric in [the parent's code-quality.md](https://github.com/DannyFestor/youmadeit/blob/main/docs/agents/code-quality.md). This file describes the gates that run today; each new gate lands together with its section here.

## Enforcement (the gates)

`make check` runs every gate, and every ticket lands with it green. CI runs the same command on every pull request that isn't a draft (`.github/workflows/ci.yml`); a draft starts no run, and marking it ready for review starts one.

- **Compiler** (`make compile`): `assembleDebug` and `compileReleaseKotlin`, with every warning an error. Assembling, and not only compiling, also fails on a `compileSdk` that is too old for a library.

With `AI_AGENT` set, `scripts/gate.sh` prints one summary line per gate and, for a failing gate, its findings. Without it, a gate prints the full output of its tool.

## Tool ownership

| Concern | Tool |
| --- | --- |
| Compiling, compiler warnings | Kotlin compiler (Kotlin Gradle plugin, built into the Android Gradle Plugin) |

## Compiler

The root `build.gradle.kts` sets, for every Kotlin compilation in every module:

- `allWarningsAsErrors = true`: a warning fails the build.
- `extraWarnings = true`: the compiler's opt-in extra checks, such as redundant modifiers and unused code. The option is listed for the pinned Kotlin version in the [Kotlin Gradle compiler options](https://kotlinlang.org/docs/gradle-compiler-options.html).

## Build setup

- One `app` module, Jetpack Compose only: no XML layouts.
- Every plugin and library version is in `gradle/libs.versions.toml`.
- Modules are configured from the root build. No convention plugins until a second Android module exists.
- The JDK is pinned in `.mise.toml`, and the Makefile runs Gradle through `mise exec`, so a `JAVA_HOME` exported by the shell cannot replace the pinned JDK.
