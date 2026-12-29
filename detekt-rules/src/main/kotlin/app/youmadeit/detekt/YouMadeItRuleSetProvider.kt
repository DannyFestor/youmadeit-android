package app.youmadeit.detekt

import dev.detekt.api.RuleSet
import dev.detekt.api.RuleSetId
import dev.detekt.api.RuleSetProvider

class YouMadeItRuleSetProvider : RuleSetProvider {
    override val ruleSetId = RuleSetId("youmadeit")

    override fun instance(): RuleSet = RuleSet(ruleSetId, listOf(::NoKDocOrBlockComment))
}
