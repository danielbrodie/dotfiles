# ECOSYSTEM.md — the image-tools family

Shared context for agents working in `driveindex`, `specimen`, or
`inspiration` (siblings under `~/Projects/` on valentine). One page, one
source of truth: each repo's CLAUDE.md imports this file. If reality drifts
from this page, fix this page in the same change.

## The three projects

- **driveindex** — answers *"where is it?"* Catalogs the ~78TB offline SATA
  drive archive into `~/.driveindex/driveindex.db` (SQLite) in a single pass
  per mounted drive: ffprobe metadata, 512px thumbnails, MiniLM text (384-d)
  + CLIP vision (512-d) embeddings. Owns all archive search/retrieval and
  the web UI. Indexes everything, judges nothing, produces nothing.
- **specimen** — answers *"what's in it?"* Extracts individual objects from
  scanned RGBA grids into normalized 512×512 self-describing assets
  (HEIF/PNG + XMP + JSON sidecars). A pure producer: its output must stay
  useful even if nothing ever catalogs it.
- **inspiration** — answers *"what do I like?"* Ingests external design
  references (are.na, Pinterest, Wikimedia Commons) with save-time
  provenance into `refs/db/images.db`, embeds with SigLIP 2 (1152-d),
  clusters/labels/searches semantically. Eagle is the regenerable view;
  the table is canonical.

## Ownership boundaries

| Concern | Owner |
|---|---|
| Archive inventory, search, embeddings-at-scale, web UI | driveindex |
| Object extraction, normalization, per-asset provenance | specimen |
| Taste, external references, curation | inspiration |

## Rules of cooperation

1. **Code stays decoupled; docs are mutually aware.** No shared crates, no
   shared workspace, no services between the repos. Cooperation happens via
   files on disk and SQLite under the contracts below. Each tool's output
   must remain useful if the other two vanish.
2. **Code awareness runs one way: specimen → driveindex, nothing else.**
   driveindex never references specimen or inspiration in code. inspiration
   references no sibling at all — it is a standalone island by design.

## The two contracts

1. **specimen sidecar JSON** (`specimen.asset/v1`, `specimen.manifest/v1`) —
   the open interface any catalog may consume. Spec:
   `specimen/docs/superpowers/specs/2026-04-26-specimen-roadmap.md` §5–§7.
2. **driveindex SQLite schema** — canonical DDL is
   `driveindex/src/store/migrations/*.sql`. A current Rust-built database
   stamps versions {1, 4}; versions 2–3 belonged to the removed legacy
   Python schema. specimen's optional hook (`--features driveindex`) upserts
   `files` rows and applies `file_tags` rows with `source='specimen'`,
   pinning acceptable versions in
   `specimen/crates/specimen-core/src/driveindex.rs::SUPPORTED_SCHEMA_VERSIONS`.

Consequences:

- **driveindex agents:** rows tagged `file_tags.source='specimen'` are a
  supported external writer, not an anomaly. Any migration touching
  `drives`, `files`, `tags`, or `file_tags` must be reflected in specimen's
  version pin and its schema fixture
  (`specimen/crates/specimen-core/tests/driveindex_upsert.rs`).
- **specimen agents:** widen the version pin deliberately, after reading the
  new migration; never populate columns beyond those the hook writes today.

## Known latent edge (named so nobody invents a grander version)

inspiration ↔ driveindex: "does my archive already contain things like this
reference / rank archive hits by my taste vector." If ever built, it is a
small standalone read-only tool that opens both SQLite files and joins at
query time. No writes across the boundary, and no shared embedding space —
CLIP 512-d and SigLIP 1152-d are not comparable; bridging them is a batch
re-embed job, not architecture.

## Do not build

- A shared Rust workspace or common-types crate.
- A unified database.
- Services, daemons, or message buses between the tools.
- Embedding-model unification "for consistency."

The test for any cross-repo proposal: does each tool's output stay useful if
the others disappear, and does the shared context still fit on this page?
