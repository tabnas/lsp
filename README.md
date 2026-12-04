# tabnas/lsp

<!-- tabnas-badges -->
[![npm](https://tabnas.github.io/status/badges/lsp-npm.svg)](https://www.npmjs.com/package/@tabnas/lsp)
[![CI](https://github.com/tabnas/lsp/actions/workflows/ci.yml/badge.svg)](https://github.com/tabnas/lsp/actions/workflows/ci.yml)
[![go](https://tabnas.github.io/status/badges/lsp-go.svg)](https://pkg.go.dev/github.com/tabnas/lsp/go)
[![crates.io](https://tabnas.github.io/status/badges/lsp-crate.svg)](https://crates.io/crates/tabnas-lsp)
[![tabnas standard](https://tabnas.github.io/status/badges/lsp-standard.svg)](https://tabnas.github.io/status/)
<!-- /tabnas-badges -->

The tabnas language server and language-server generator.

One LSP server serves **every** tabnas grammar: fleet plugins,
serialized `GrammarSpec` data, or BNF-dialect text added dynamically
through workspace configuration, and the same machinery **generates**
standalone single-language servers (Node packages, Go binaries or
Rust binaries) plus the editor plugins to use them, from one parser
module or grammar.

```
# the unified server
npx --package=@tabnas/lsp tabnas-lsp --stdio

# a branded single-language server + editor plugins
npx --package=@tabnas/lsp tabnas-lsp-gen \
  --spec my-grammar.json --language-id mydsl --out mydsl-tools
```

(`--package` is required: this package ships two bins and neither is
named `@tabnas/lsp`, so `npx @tabnas/lsp …` cannot select one, and a
bare `npx tabnas-lsp-gen` would fetch whatever unrelated package holds
that name on the registry.)

Diagnostics (multi-error, via engine recovery), completion (engine
continuations), semantic tokens (reconciled lex trace), and outline
(post-process rule events) are derived from the grammar itself: no
per-language feature code.

| Where | What |
|---|---|
| [`doc/design.md`](doc/design.md) | the design: architecture, prior art, the dynamic/static lanes, security, roadmap |
| [`AGENTS.md`](AGENTS.md) | working in this repo: layout, contracts, commands |
| [`ts/`](ts/) | canonical TypeScript package `@tabnas/lsp` (server, loaders, generator) |
| [`go/`](go/) | Go port `github.com/tabnas/lsp/go` (pipeline + stdio server library) |
| [`rs/`](rs/) | Rust port, crate `tabnas-lsp`: the pipeline as a library for Rust hosts, and the unified `tabnas-lsp` server |
| [`editors/`](editors/) | generated multi-language editor plugins for the unified server |
| [`test/fixtures/`](test/fixtures/) | cross-runtime conformance fixtures (the TS↔Go↔Rust parity contract) |

Part of the [tabnas](https://tabnas.dev) project. MIT licensed.
