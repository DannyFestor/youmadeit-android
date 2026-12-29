# Code quality standard

The checkable standard for the Android client, from the Code quality gates map (#1). It enforces the cross-repo rubric in [the parent's code-quality.md](https://github.com/DannyFestor/youmadeit/blob/main/docs/agents/code-quality.md). This file describes the gates that run today; each new gate lands together with its section here.

## Enforcement (the gates)

`make check` runs every gate, and every ticket lands with it green. CI runs the same command on every pull request that isn't a draft (`.github/workflows/ci.yml`); a draft starts no run, and marking it ready for review starts one.

- **Formatting** (`make format-check`): Spotless runs ktlint in check mode and fails on any unformatted file.
- **detekt** (`make lint`): every rule on, with type resolution and the Compose rules; any finding fails.
- **Android Lint** (`make android-lint`): every Android Lint check, any finding fails, no baseline.
- **Compiler** (`make compile`): `assembleDebug` and `compileReleaseKotlin`, with every warning an error. Assembling, and not only compiling, also fails on a `compileSdk` that is too old for a library. It also compiles the `detekt-rules` module.
- **Tests** (`make test`): `./gradlew test` runs every module's unit tests, among them the tests of the custom comment rule.

With `AI_AGENT` set, `scripts/gate.sh` prints one summary line per gate and, for a failing gate, its findings. Without it, a gate prints the full output of its tool.

## Tool ownership

| Concern | Tool |
| --- | --- |
| Formatting | ktlint, run through Spotless. The only formatter |
| Code smells, complexity, Compose mistakes | detekt, with the Compose rules as a detekt plugin |
| Comments | `NoKDocOrBlockComment`, a custom detekt rule in the `detekt-rules` module |
| Android platform problems: manifest, resources, icons, API levels, newer tool versions | Android Lint |
| Compiling, compiler warnings | Kotlin compiler (Kotlin Gradle plugin, built into the Android Gradle Plugin) |

## Formatting

- `make format` applies formatting (`./gradlew spotlessApply`); fix formatting with it, never by hand.
- The style is set in `.editorconfig`: `ktlint_official` with experimental rules on and a maximum line length of 100. Spotless, the ktlint CLI and the ktlint plugin in Android Studio all read it. The ktlint version is `ktlint` in `gradle/libs.versions.toml`.
- Covered: every `.kt` file and every `*.gradle.kts` build script.
- Excluded: `build/` folders, and the `.kt` files under any `generated/` folder, which is where the client generated from the contract goes, so that generated code keeps what the generator emits.
- Format-on-edit: the `PostToolUse` hook in `.claude/settings.json` runs `.claude/hooks/format-kotlin.sh` after an edit or write. It formats only the `.kt` or `.kts` file just edited, with the ktlint CLI at the version in `gradle/libs.versions.toml` and the repo's `.editorconfig`, and never starts Gradle. It skips files under a `build/` or `generated/` folder (it formats every `.kts`, where Spotless checks only `*.gradle.kts`). Findings ktlint can't fix, and a failure to fetch the CLI, come back to the agent as the hook's error. The first run downloads the CLI jar into `.gradle/ktlint/` and checks it against the SHA-256 pinned in the repo (`ktlintCliSha256` in `gradle/libs.versions.toml`, next to `ktlint`). Bumping `ktlint` means bumping the hash too, taken from the `.sha256` file Maven Central publishes next to the jar; the hook fails on a mismatch.
- `.editorconfig` is a configuration input of the root build, so editing it reruns the gate with the new settings.
- `ktlint_function_naming_ignore_when_annotated_with = Composable` lets `@Composable` functions use PascalCase names.
- `ktlint_standard_no-unused-imports = enabled` turns on the unused-imports rule, which ktlint 1.8.0 leaves off by default.

## detekt

- **Gate** (`make lint`, `./gradlew detektMain`): detekt runs after the formatting check, once per build variant, with type resolution: the classpath of each variant's compiled classes. The plain `detekt` task has no type resolution and is not part of the gate.
- **Every rule on, zero tolerance:** `allRules = true` on top of detekt's defaults, `failOnSeverity = Info` so that any finding fails the gate, and no baseline file. A finding is fixed in the code.
- **Compose rules:** `io.nlopez.compose.rules:detekt` loads as a detekt plugin (`detektPlugins`), and only there: never as a ktlint rule set, so a finding is never reported twice. With `allRules` its opt-in rules are on too.
- **Limits:** a function's cyclomatic complexity is at most 10 (`allowedComplexity`) and its nesting depth at most 5 (`allowedDepth`), as in the app's `mago.toml`.
- **Scope:** the production and test sources of every variant (`detektMain`, `detektTest`). Build scripts are not analysed by detekt; ktlint formats them.
- **No rule requires a comment:** the `UndocumentedPublic*` rules are off.
- **Excluded:** the `generated/` folders.
- **Comments:** `NoKDocOrBlockComment` (rule set `youmadeit`) reports every KDoc (`/** */`) and block (`/* */`) comment. A finding says to rename the code or extract a function so that its name says what the comment says. A test in `detekt-rules` loads `config/detekt/detekt.yml` and fails when the rule is not active there. Do not suppress it: the reason behind a choice goes in the commit message, the PR or the spec.
- **Config:** `config/detekt/detekt.yml` holds the limits, the rules switched off and the activation of the custom rule. The versions are `detekt` and `composeRules` in `gradle/libs.versions.toml`. detekt 2 is still a pre-release: the Compose rules require it, and detekt 1.23 registers no type-resolution task for a project on the Android Gradle Plugin's built-in Kotlin.

### Rules switched off

A rule is switched off only when ktlint already covers it, it has shown a false positive, or it requires a comment, with the reason beside it in `config/detekt/detekt.yml`.

| Rule | Reason |
| --- | --- |
| `UndocumentedPublicClass`, `UndocumentedPublicFunction`, `UndocumentedPublicProperty` | No rule requires a comment |
| `ClassNaming` | ktlint: `standard:class-naming` |
| `EnumNaming` | ktlint: `standard:enum-entry-name-case` |
| `FunctionNaming` | ktlint: `standard:function-naming`; it also flagged `@Composable` PascalCase names |
| `PackageNaming` | ktlint: `standard:package-name` |
| `MultilineRawStringIndentation` | ktlint: `standard:string-template-indent`, which asks for a different indent |
| `MaxLineLength` | ktlint: `standard:max-line-length` |
| `ModifierOrder` | ktlint: `standard:modifier-order` |
| `NewLineAtEndOfFile` | ktlint: `standard:final-newline` |
| `TrailingWhitespace` | ktlint: `standard:no-trailing-spaces` |
| `UnusedImport` | ktlint: `standard:no-unused-imports` |
| `WildcardImport` | ktlint: `standard:no-wildcard-imports` |

`FunctionNameMaxLength` is off only for `test` and `androidTest` sources, where a test name is a sentence in backticks.

### Suppressions

`@Suppress` names exactly one rule, at the narrowest scope, with a reason on the line directly above it. A rule that keeps getting suppressed is switched off in `config/detekt/detekt.yml` instead, with its reason.

## Android Lint

- **Gate** (`make android-lint`, `scripts/android-lint.sh`): the Gradle `lint` task on the `app` module, run with the Makefile's Gradle command.
- **Strictness:** the `lint` block in `app/build.gradle.kts` sets `checkAllWarnings`, `warningsAsErrors` and `abortOnError`, and `explainIssues = false` so that the text report holds findings only. There is no baseline file, and a finding is fixed in the code or the config, never recorded in a baseline.
- **Output:** with `AI_AGENT` set, the gate prints the lint text report (each finding and the count) and drops Gradle's own framing; without it, Gradle prints its normal output. The script reads `app/build/reports/lint-results-*.txt`, and falls back to Gradle's own output when no report was written. The HTML, SARIF and XML reports are in the same folder.
- **Checks switched off:** `AndroidGradlePluginVersion`, `GradleDependency` and `NewerVersionAvailable`, in `disable` of the `lint` block. Each one fails when a newer Gradle, plugin or library version exists, so the gate would go red on an unrelated pull request the day a version ships. Version bumps are their own changes, not a gate.

## Compiler

The root `build.gradle.kts` sets, for every Kotlin compilation in every module:

- `allWarningsAsErrors = true`: a warning fails the build.
- `extraWarnings = true`: the compiler's opt-in extra checks, such as redundant modifiers and unused code. The option is listed for the pinned Kotlin version in the [Kotlin Gradle compiler options](https://kotlinlang.org/docs/gradle-compiler-options.html).

## Build setup

- One Android module, `app`, Jetpack Compose only: no XML layouts. The only other module is the JVM module `detekt-rules`.
- `detekt-rules`: a JVM module with the custom detekt rules, loaded as a `detektPlugins` dependency by the root build for every module, itself included. A rule set's bundled `config.yml` is not read at run time, so each rule is activated in `config/detekt/detekt.yml`.
- Every plugin and library version is in `gradle/libs.versions.toml`.
- Modules are configured from the root build. No convention plugins until a second Android module exists.
- The JDK is pinned in `.mise.toml`, and the Makefile runs Gradle through `mise exec`, so a `JAVA_HOME` exported by the shell cannot replace the pinned JDK.
