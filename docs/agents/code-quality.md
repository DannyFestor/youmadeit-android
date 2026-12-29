# Code quality standard

The checkable standard for the Android client, from the Code quality gates map (#1). It enforces the cross-repo rubric in [the parent's code-quality.md](https://github.com/DannyFestor/youmadeit/blob/main/docs/agents/code-quality.md). This file describes the gates that run today; each new gate lands together with its section here.

## Enforcement (the gates)

`make check` runs every gate, and every ticket lands with it green. CI runs the same command on every pull request that isn't a draft (`.github/workflows/ci.yml`); a draft starts no run, and marking it ready for review starts one.

- **Formatting** (`make format-check`): Spotless runs ktlint in check mode and fails on any unformatted file.
- **Compiler** (`make compile`): `assembleDebug` and `compileReleaseKotlin`, with every warning an error. Assembling, and not only compiling, also fails on a `compileSdk` that is too old for a library.

With `AI_AGENT` set, `scripts/gate.sh` prints one summary line per gate and, for a failing gate, its findings. Without it, a gate prints the full output of its tool.

## Tool ownership

| Concern | Tool |
| --- | --- |
| Formatting | ktlint, run through Spotless. The only formatter |
| Compiling, compiler warnings | Kotlin compiler (Kotlin Gradle plugin, built into the Android Gradle Plugin) |

## Formatting

- `make format` applies formatting (`./gradlew spotlessApply`); fix formatting with it, never by hand.
- The style is set in `.editorconfig`: `ktlint_official` with experimental rules on and a maximum line length of 100. Spotless, the ktlint CLI and the ktlint plugin in Android Studio all read it. The ktlint version is `ktlint` in `gradle/libs.versions.toml`.
- Covered: every `.kt` file and every `*.gradle.kts` build script.
- Excluded: `build/` folders, and the `.kt` files under any `generated/` folder, which is where the client generated from the contract goes, so that generated code keeps what the generator emits.
- Format-on-edit: the Claude Code `PostToolUse` hook in `.claude/settings.json` runs `.claude/hooks/format-kotlin.sh` after every edit or write. It formats only the `.kt` or `.kts` file just edited, with the ktlint CLI at the same version and `.editorconfig` as Spotless, and never starts Gradle. The first run downloads the CLI jar into `.gradle/ktlint/`, checked against Maven Central's SHA-256. Findings ktlint can't fix come back to the agent as the hook's error. The hook skips the same `build/` and `generated/` folders as Spotless.
- A running Gradle daemon keeps the `.editorconfig` it first read: after editing it, run `./gradlew --stop`.

## Compiler

The root `build.gradle.kts` sets, for every Kotlin compilation in every module:

- `allWarningsAsErrors = true`: a warning fails the build.
- `extraWarnings = true`: the compiler's opt-in extra checks, such as redundant modifiers and unused code. The option is listed for the pinned Kotlin version in the [Kotlin Gradle compiler options](https://kotlinlang.org/docs/gradle-compiler-options.html).

## Build setup

- One `app` module, Jetpack Compose only: no XML layouts.
- Every plugin and library version is in `gradle/libs.versions.toml`.
- Modules are configured from the root build. No convention plugins until a second Android module exists.
- The JDK is pinned in `.mise.toml`, and the Makefile runs Gradle through `mise exec`, so a `JAVA_HOME` exported by the shell cannot replace the pinned JDK.
