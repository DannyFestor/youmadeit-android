package app.youmadeit.detekt

import dev.detekt.api.RuleSetProvider
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.util.ServiceLoader

class YouMadeItRuleSetProviderTest {
    @Test
    fun `detekt discovers the rule set through the service loader`() {
        val ruleSetIds = ServiceLoader.load(RuleSetProvider::class.java).map { it.ruleSetId.value }

        assertThat(ruleSetIds).contains("youmadeit")
    }
}
