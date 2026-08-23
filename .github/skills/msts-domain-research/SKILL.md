---
name: msts-domain-research
description: 'Research and document Microsoft Train Simulator (MSTS) domain knowledge for the FreeTrainSimulator wiki. Use for Kuju/SIMISA/STF formats, TDB/RDB, tsection.dat, world files, routes, paths, activities, rolling stock, shapes, signals, local archive documents, internet research, source provenance, evidence comparison, or continuing the MSTS documentation roadmap.'
argument-hint: 'Topic or format to research, such as tsection.dat, world files, or TDB track items'
user-invocable: true
disable-model-invocation: false
---

# MSTS Domain Research

Build comprehensive, preservation-oriented MSTS documentation from multiple independent kinds of evidence. The primary work is recovering sources, describing formats and relationships, cataloging observed variants, and recording uncertainty. Do not let tooling or runtime validation displace missing documentation coverage, and do not treat FTS or Open Rails parser code as the specification.

## Start Here

1. Read [the continuation checkpoint](./references/continuation.md).
2. Read `MSTS-Content.md` for scope, evidence classes, conventions, and roadmap.
3. Read `MSTS-Research-Sources.md` for verified document identities and preservation status.
4. Read the existing topic page before researching or editing it.
5. Read the **Wiki repository organization** section in `Code-Development.md` before creating, renaming, reorganizing, or substantially expanding pages. Follow its flat-page naming, sidebar, asset, and long-page navigation conventions.
6. Inspect `git status --short --untracked-files=all`; preserve unrelated and user-authored changes.

## Research Procedure

1. Define one narrow question, such as the positional fields in `TrVectorSection` or the precedence of global and route `tsection.dat`.
2. Build a proportionate claim/evidence matrix before writing:
   - original Microsoft/Kuju documentation or supplied files;
   - observed original and community content;
   - repeatable MSTS or editor experiments, when existing evidence cannot resolve an important claim;
   - independent implementations such as TSRE5;
   - derived FTS/Open Rails implementations;
   - community research and tutorials;
   - explicitly marked inference.
3. Seek at least two evidence classes for important field semantics when available. Shared FTS/Open Rails ancestry counts as one derived implementation lineage, not independent corroboration. Lack of experimental confirmation must not block documenting structure, observed variants, implementation behavior, and open questions with accurate labels.
4. Record source identity before using it: author, title, edition/date, page/section, stable URL, local filename, hash when relevant, and provenance uncertainty.
5. Separate facts, observed variants, implementation behavior, conflicts, and unknowns. Never silently resolve disagreement.
6. Update the source register when a document is identified, a public copy is found, or provenance changes.
7. Add the smallest useful topic-page increment and retain unknown fields needed for round trips. Prefer completing missing format families and deepening partial schemas over building research tooling.
8. Run [the wiki validator](./scripts/validate-wiki.ps1) and editor diagnostics.
9. Update the continuation checkpoint when the roadmap, verified findings, source inventory, commands, or known pitfalls change materially.

## Writing Rules

- Keep serialization, file schema, and domain model separate.
- State purpose, location, encoding variants, grammar, records, units, index bases, cross-file references, invariants, producer differences, and unknowns.
- Preserve source spelling, including historical misspellings such as `HazzardItem`.
- Use short examples that do not reproduce non-redistributable content.
- Cite page or section numbers for document-derived technical claims.
- Use stable original URLs where possible, then preservation URLs such as Internet Archive.
- A local path is a research location, not a public citation.
- A hash proves byte identity only; it does not prove authorship or correctness.

## Source Handling

- `<MSTS_DOCS_ROOT>` denotes the local, read-only document archive. Resolve it at runtime from the `MSTS_DOCS_ROOT` environment variable, repository-local memory, or by asking the user. Never write the resolved machine-specific path into tracked files.
- Treat `<MSTS_DOCS_ROOT>` and all files below it as read-only.
- Do not install research utilities globally. Use an isolated temporary directory and remove it afterward.
- Open legacy Word documents read-only with macros disabled; always close documents and quit Word in a `finally` block.
- Do not use Word to import PDFs; this previously hung. Prefer a temporary PDF parser.
- Do not label the 2001 Word notes official Microsoft/Kuju documentation until publisher or distribution provenance is verified.

## Validation

Validation in this repository normally means checking the documentation itself. Corpus inspection and MSTS/Route Editor experiments are optional evidence-gathering techniques, not the documentation roadmap or a prerequisite for publishing carefully qualified findings.

From the wiki root:

```powershell
& .\.github\skills\msts-domain-research\scripts\validate-wiki.ps1
```

The script checks MSTS pages and the sidebar for unresolved wiki links, then runs `git diff --check`. Use `-AllMarkdown` only when intentionally checking the whole historical wiki; one unrelated legacy link may still need repair.
