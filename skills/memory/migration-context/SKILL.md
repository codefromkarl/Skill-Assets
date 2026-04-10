---
name: migration-context
description: Use when the task is fundamentally about legacy-to-target migration reasoning rather than immediate code lookup. Triggers include old→new domain mapping, old module → new module routing, preserve-vs-redesign decisions, migration baselines, known gaps, and reusable migration workflows.
---

# Migration Context

Use this skill when a task is primarily about **migration reasoning** between a legacy project and a target project.

This skill is especially intended for the current **Starsector → Stardrifter** migration knowledge layer.

It should be used before exact code retrieval when the task asks things like:

- which Stardrifter domain should this old Starsector concern map to?
- which target module or layer should I inspect first?
- is this old concept preserved, split, formalized, downgraded, or replaced?
- should this concern be preserved or redesigned?
- is this a known migration gap or just a lookup problem?
- what reusable workflow should be followed for this migration task?

## Primary OpenViking resources to consult first

- `viking://resources/starsector-migration/mapping/domains`
- `viking://resources/starsector-migration/mapping/modules`
- `viking://resources/starsector-migration/mapping/concepts`
- `viking://resources/starsector-migration/decisions/core-migration`
- `viking://resources/starsector-migration/workflows/core-migration`
- `viking://resources/starsector-migration/gaps/core-gaps`

## Use this skill when

- the task is about migration semantics rather than exact implementation lookup
- the user asks how an old system maps into a new one
- the user asks which domain/module should be the migration target
- the task needs baseline or authority context before looking at code
- the task needs a preserve-vs-redesign judgment
- the task needs known migration gap awareness

## Do NOT use this skill as the only tool when

- the user asks for exact code/files/tests/APIs
- the user asks where current implementation lives
- the task is pure repo navigation without migration reasoning

In those cases, use `repo-search` after this skill if exact code lookup is still needed.

## Recommended sequence

1. Query the OpenViking migration resources above.
2. Determine:
   - target domain
   - target module/layer
   - semantic mapping status
   - whether a decision or gap already exists
3. If exact code lookup is still needed, use `repo-search` next.
4. If the task produced a new stable migration conclusion, write it back using:
   - `ov_note_structured`
   - `ov_used`
   - `ov_commit`

## Expected output

Return answers in this order:

1. **Migration interpretation**
   - what the old concern maps to in Stardrifter
2. **Target layer / module guidance**
   - which domain/module/layer should be inspected first
3. **Authority guidance**
   - which baseline/decision/workflow/gap doc is most relevant
4. **Next retrieval step**
   - whether to continue with exact code lookup via `repo-search`

## Practical rule of thumb

Use this skill to answer:

> “What does this old thing mean in the new system?”

Use `repo-search` to answer:

> “Where is the new system’s exact implementation?”
