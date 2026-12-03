# Domain Docs

How coding agents and engineers consume this repository's domain documentation.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root, or
- **`GLOSSARY-MAP.md`** at the repo root if it exists: it points to one `GLOSSARY.md` per bounded context. Read each one relevant to the task.
- **`docs/adr/`**: read ADRs that touch the area you are changing. In multi-context repos, also check `src/<context>/docs/adr/`.

If any of these files do not exist yet, proceed silently. Create `GLOSSARY.md` or `docs/adr/` lazily when terms or durable architectural trade-offs crystallize.

## File structure

Single-context repo (most repos):

```text
/
├── GLOSSARY.md
├── docs/
│   └── adr/
│       ├── 0001-example-decision.md
│       └── ...
└── src/
```

Multi-context repo (`GLOSSARY-MAP.md` at root):

```text
/
├── GLOSSARY-MAP.md
├── docs/
│   └── adr/
└── src/
    ├── ordering/
    │   ├── GLOSSARY.md
    │   └── docs/adr/
    └── billing/
        ├── GLOSSARY.md
        └── docs/adr/
```

## Rules

- Use the exact terms defined in `GLOSSARY.md` across code, issues, PRs, and tests. Do not introduce synonyms listed under `_Avoid_`.
- Keep `GLOSSARY.md` free of implementation details, specs, or scratch notes.
- Create an ADR only when all three hold: hard to reverse, surprising without context, and a genuine trade-off between real alternatives.
- If a change contradicts an existing ADR, flag the conflict explicitly instead of silently overriding it.
