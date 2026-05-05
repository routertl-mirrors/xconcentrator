# Mirror notes

This repository is a one-shot SVN→git bridge of the OpenCores project
[`xconcentrator`](https://opencores.org/projects/xconcentrator). Curated by
djmazure under the `routertl-mirrors` GitHub org so the routertl scanner
(git-only) can ingest it; routertl-mirrors entries land in the registry at
`registry.routertl.dev` under namespace `opencores`.

## Provenance

- **Upstream**: <https://opencores.org/projects/xconcentrator>
- **Imported revision**: r6 (single `svn export` snapshot)
- **Snapshot date**: 2026-05-05
- **License**: preserved verbatim from the SVN trunk — see `LICENSE` /
  source-file headers.
- **README**: preserved verbatim.
- **HDL**: untouched. Only this `MIRROR_NOTES.md` is added on top of
  the original snapshot.

## Why this exists

OpenCores' SVN-only repos can't be ingested by the routertl scanner
directly (D.78 deferred SVN scanner support indefinitely). This mirror
is the per-cherry workaround: a single `svn export` snapshot, hosted
on GitHub, that the scanner can clone normally. See [RTL-P3.234][doc]
for the fork-curate doctrine.

[doc]: https://github.com/djmazure/routertl/issues

## Author courtesy

OpenCores authors are typically dormant (5–15y inactivity); the SVN
identity rarely surfaces a contactable email. If you are the original
author and want this mirror retired, open an issue here or contact
djmazure@gmail.com — the mirror retires within 24h, no questions asked.

## Refresh policy

Single snapshot. To refresh against a newer SVN revision, the workflow is:

1. `tools/oc_svn_to_mirror.sh xconcentrator` (this script) re-runs the bridge.
2. The new commit appends on top; the old snapshot revision is preserved
   in this file's git history.
