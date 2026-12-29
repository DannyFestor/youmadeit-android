package app.youmadeit.detekt

import dev.detekt.api.Config
import dev.detekt.api.valueOrDefault
import dev.detekt.core.config.YamlConfig
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.nio.file.Files
import java.nio.file.Path

class RepoDetektConfigTest {
    @Test
    fun `the repo config activates the comment rule`() {
        val repoConfig =
            Files
                .newBufferedReader(Path.of("..", "config", "detekt", "detekt.yml"))
                .use(YamlConfig::load)

        val isActive =
            repoConfig
                .subConfig("youmadeit")
                .subConfig("NoKDocOrBlockComment")
                .valueOrDefault(Config.ACTIVE_KEY, false)

        assertThat(isActive).isTrue()
    }
}
