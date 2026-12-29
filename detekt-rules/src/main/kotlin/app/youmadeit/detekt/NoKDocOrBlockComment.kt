package app.youmadeit.detekt

import com.intellij.psi.PsiComment
import com.intellij.psi.PsiElement
import dev.detekt.api.Config
import dev.detekt.api.Entity
import dev.detekt.api.Finding
import dev.detekt.api.Rule
import org.jetbrains.kotlin.lexer.KtTokens

class NoKDocOrBlockComment(
    config: Config,
) : Rule(
        config,
        "KDoc and block comments are not allowed.",
    ) {
    override fun visitElement(element: PsiElement) {
        super.visitElement(element)
        if (element is PsiComment) {
            when (element.tokenType) {
                KtTokens.DOC_COMMENT -> reportComment(element, "A KDoc comment")
                KtTokens.BLOCK_COMMENT -> reportComment(element, "A block comment")
            }
        }
    }

    private fun reportComment(
        comment: PsiComment,
        kind: String,
    ) {
        report(
            Finding(
                Entity.from(comment),
                "$kind is not allowed. Rename the code or extract a function so that its name " +
                    "says what the comment says.",
            ),
        )
    }
}
