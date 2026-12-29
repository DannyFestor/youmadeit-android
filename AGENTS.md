# You Made It — android

The Kotlin Android client. Product docs, the voice guide, the glossary and the decisions that cross repos live in the parent repo, `youmadeit`, which holds this clone in its `android/` folder.

## Code quality

Code names its intent. This repo's gates and tool ownership are in `docs/agents/code-quality.md`; the cross-repo rubric they enforce is in the parent's `docs/agents/code-quality.md`. `make check` runs every gate.

## Pull requests

Open every PR as a draft (`gh pr create --draft`). A draft starts no CI run. Run `gh pr ready` only once `make check` passes locally; CI then runs `make check` on the ready PR.

## Voice

Every user-facing word follows the parent's voice guide, `docs/voice.md`: the companion doctrine, the never-pressure vocabulary, and the canonical moments table.

## Agent skills

### Issue tracker

Issues about the Android client live as GitHub issues in this repo; product-wide and cross-repo issues live in the parent. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical triage labels use the default names: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

The glossary is the parent's `GLOSSARY.md`. Decisions inside the Android client are in this repo's `docs/adr/`; decisions that cross repos are in the parent's. See `docs/agents/domain.md`.
