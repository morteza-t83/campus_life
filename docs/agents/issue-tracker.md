# Issue tracker: Local Markdown

Publish implementation tickets as one file each under `.scratch/campus-life/issues/<NN>-<slug>.md`, numbered from 01 in dependency order. The index is `.scratch/campus-life/README.md`. The approved specification remains [SPEC.md](../SPEC.md); avoid a duplicate spec.

Read a referenced ticket directly. Use **Blocked by** links for hard technical prerequisites only; all listed blockers must be `resolved` before starting. **Recommended order** is guidance rather than a blocking edge. Follow P0–P3 scheduling in the shared acceptance rules while allowing independent work within each priority.

Use the [triage vocabulary](triage-labels.md) for **Status**. Once implementation is explicitly authorized, claim work by recording `claimed` before editing. Leave ownership unspecified unless explicitly assigned by the user; follow the ownership rule in [AGENTS.md](../../AGENTS.md). Append relevant discussion under `## Comments`; on completion, record acceptance evidence under `## Verification` and set `resolved`.

Every ticket must link to the shared acceptance rules and preserve the implementation hold. `ready-for-agent` describes specification readiness; it does not authorize implementation. Publication creates local files only, not GitHub issues. Preserve existing records when updating tickets and do not close or modify a parent issue.
