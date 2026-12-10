# ci/

One CI script lives here: `rust/run.sh`, the Rust gate, which the
`ci-rust` job in `ci.yml` runs and which you can run locally as it is
(it formats, builds, tests, runs the doctests, clippy and rustdoc, all
through the MSRV toolchain and with every cargo command `--locked`, so
every crate comes from crates.io at the version `rs/Cargo.lock`
records). The other workflows under `.github/workflows/` carry their
own steps: `ci.yml` builds and tests the TypeScript and Go runtimes
against the engine releases their manifests name, from npm and the Go
module proxy, with no other repository cloned, and `docs.yml` runs the
prose gate (`make prose` runs the same check locally).

To change CI, edit `.github/workflows/` in a reviewed pull request.
Session credentials push workflow files (admin `DECISIONS.md` ADR-8, as
amended 2026-09-24), so staging a workflow here first for a maintainer
to promote is optional. Sessions still cannot push tags, so a maintainer
pushes any tag that a tag-triggered workflow needs.

The amendment also asks for the same change in `tabnas/admin` wherever
admin keeps a copy of the workflow. If admin's `rollout/workflows/`
holds a `lsp__<file>` template for the workflow you changed, make
the same edit there: admin `scripts/verify.sh` compares each template
with its deployed copy, and a maintainer's
`rollout/apply-workflows.sh --apply` would push the older text back over
yours.

## Promoted, 2026-09-22

The one file that was staged here is now live, moved by the rollout
script rather than edited: `workflows/docs.yml` is
`.github/workflows/docs.yml`. Nothing is pending. Read the workflow
itself rather than a description of it here.
