package app.youmadeit.detekt

import dev.detekt.api.Config
import dev.detekt.test.lint
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class NoKDocOrBlockCommentTest {
    private val rule = NoKDocOrBlockComment(Config.empty)

    private fun reportedLines(code: String): List<Int> =
        rule.lint(code).map {
            it.entity.location.source.line
        }

    @Test
    fun `reports a KDoc comment on a declaration`() {
        val lines =
            reportedLines(
                """
                /** Adds two numbers. */
                fun add(a: Int, b: Int) = a + b
                """.trimIndent(),
            )

        assertThat(lines).containsExactly(1)
    }

    @Test
    fun `reports a multi-line KDoc comment on the line it starts`() {
        val lines =
            reportedLines(
                """
                class Greeter {
                    /**
                     * Says hello.
                     */
                    fun greet() = "hello"
                }
                """.trimIndent(),
            )

        assertThat(lines).containsExactly(2)
    }

    @Test
    fun `reports a block comment inside a function body`() {
        val lines =
            reportedLines(
                """
                fun total(values: List<Int>): Int {
                    /* skip nothing */
                    return values.sum()
                }
                """.trimIndent(),
            )

        assertThat(lines).containsExactly(2)
    }

    @Test
    fun `reports a block comment at the top level`() {
        val lines =
            reportedLines(
                """
                /* licence text */
                package sample

                fun one() = 1
                """.trimIndent(),
            )

        assertThat(lines).containsExactly(1)
    }

    @Test
    fun `points the fix at a rename or an extraction`() {
        val messages = rule.lint("/** Adds. */\nfun add() = 1").map { it.message }

        assertThat(
            messages,
        ).singleElement().asString().containsIgnoringCase("rename").containsIgnoringCase("extract")
    }

    @Test
    fun `ignores a line comment`() {
        val lines = reportedLines("fun one() = 1 // the only one")

        assertThat(lines).isEmpty()
    }

    @Test
    fun `ignores comment markers inside a string literal`() {
        val lines =
            reportedLines(
                """
                val open = "/*"
                val doc = "/**"
                val close = "*/"
                val glob = "src/**/*.kt"
                """.trimIndent(),
            )

        assertThat(lines).isEmpty()
    }

    @Test
    fun `ignores a file with no comments`() {
        val lines = reportedLines("fun one() = 1")

        assertThat(lines).isEmpty()
    }
}
