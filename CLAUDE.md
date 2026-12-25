# F-Zero GX (GFZE01) matching decompilation

Matching decompilation of F-Zero GX built on decomp-toolkit / dtk-template.
Targets: `sys/main.dol` plus fifteen RELs (fourteen shipped as `files/fze.*.rel`
and `main.rel`, which `tools/prepare_orig.py` derives from `enemy_line/line__.bin`).
`ninja` must always end with `16 files OK`.

## What "done" means (owner, 2026-10-04; rewritten 2026-12-25 at the owner's request)

**A byte match is the proof, not the goal. The goal is source that the original programmers would recognise, that
rebuilds every retail executable exactly, and that anyone could port (the recompilable USA reconstruction, owner,
2026-11-20).** The project is complete when every row holds at one published commit:

| Standard | Check |
|---|---|
| **Exact.** All 16 GFZE01 executables rebuild byte for byte from source; PAL and NTSC-J keep doing so. | three region builds, `dtk shasum -c`, 100% functions and data |
| **Whole.** Each original source file is one file, compiled as one unit with its measured compiler and flags, and owns its typed data. No blobs, primers, remapped pools or generated units. | `uv run tools/scope_metrics.py`: `*_multi_unit`, `pool_remapped_units`, `primer`, `scaffolding_names` = 0 |
| **Natural.** What was C is ordinary C. Assembly only with evidence that the original was assembly. | `uv run tools/fzgx.py honest`, `docs/ASM_POLICY.md` |
| **Honest.** Nothing artificial passes for original code: every device, stripped-code stand-in and inferred compiler is marked, counted and explained. | no unmarked device; `devices` holds only what ASM_POLICY 3b lists |
| **Portable.** No pointer kept in an integer, byte-offset view or endian trick in game code; hardware and SDK behind interfaces. | `hostlink.py`, `hostrun.py`, `hostgx.py`, `shiftable.py`, `hostmodel.py` in `tools/consolidate/` |
| **Readable.** Functions, globals, shared types, fields, states and flags have names their use supports; repeated code is the function or macro it was. | `fn_named`, `unk_views` = 0; review for the rest |
| **Accounted for.** `docs/BACKLOG.md` has no open item, only measured blockers. | read it |

Rules that follow:

- **Devices.** A device is anything that only steers MWCC (`WARNING: compiler-diff device, not original code`).
  Zero is the aim. Four remain with no known natural form; `docs/ASM_POLICY.md` 3b documents them, and
  `include/must_match.h` keeps the three that are in source out of every other compiler's build. They do not block
  completion, but they always count: say "complete with 4 documented devices", never "no devices". No new device joins
  them without its own search, marker and the owner's approval. Do not search the four again without new evidence.
- **Stand-ins** for functions the original linker stripped (`LOST CODE`, docs/LOST_CODE.md) are not devices (owner,
  2026-12-17). They are counted apart and replaced when evidence for the original appears.
- **Never trade truth for a match or a name.** An unproved name, type, file boundary or compiler is written down as
  inferred, with its evidence. Matching bytes do not prove a name, a type or host-only code right.
- **Clean provenance.** No retail bytes, assets, leaked source or code copied from unlicensed projects. Other
  decompilations are evidence for conventions and SDK facts; F-Zero AX (`GFZJ8P`, owner-supplied) only for file
  boundaries and names. Never commit or copy its bytes.
- **Report** matched, natural C and devices remaining, plus whatever above is still open.

We do not write the port. Requirements R1-R7 are in `docs/RECOMPILATION_SCOPE.md`. The file map, whole files and data
ownership are done; what is open is naming, readability and portability (`docs/BACKLOG.md`).

**Delivery.** The owner gives standing authorization to commit and publish every verified progress batch without asking
again, through the approved `tools/fleet_integrator.py` publisher and its unchanged gates. First
consolidate already-merged approved GitHub main changes with accepted local work. Preserve dirty
user checkouts and independently read back the exact published SHA. Any agent may pull and merge open PRs unless the
owner says otherwise (owner, 2026-11-27): merge each PR as a `--no-ff` commit, pass the three-region build, `dtk shasum`
and lint, then publish through the publisher. See AGENTS.md and PROJECT_MEMORY.md for the durable delivery contract.

**Active scope (owner, 2026-11-20):** recompilable USA (`GFZE01`) reconstruction (R1–R7 in
`docs/RECOMPILATION_SCOPE.md`, work order: TU map → TU collapse → data ownership → platform
boundary & portable game C, with devices/natural C/naming alongside) while keeping all 16 retail
executables byte-identical. Standing delivery, PR merge, local SDK/publisher, and permanent
source-import (`nkhoit`) policies live in `AGENTS.md` and `PROJECT_MEMORY.md`.

Two metrics, and the difference between them matters:

    `fzgx report`      objdiff's matched_functions / complete_units -- SOFT
    `fzgx honest`      matched functions that have a compiled C body -- HONEST

The soft number credits functions that were never written in C, because a function inside a
retail auto object matches by construction (docs/findings/280). Giving such a function its own
split *lowers* both counters with nothing regressing, so the soft number cannot answer "did
that change help". `fzgx honest --closure` is the authored-source steering table: per module, what
is authored and what each module still costs.

## Where to look

Read the one that matches the work before starting it:

- **Before starting work** → `tools/sync_upstream.sh`: merges upstream into `main` (including PRs
  upstream merged from rebuilt branches) and gates it; work on a stale `main` conflicts at PR time.
- **Open work and blockers** → `docs/BACKLOG.md`; counts come from `uv run tools/fzgx.py scope`.
- **Data ownership, TU collapse** → `tools/consolidate/README.md`, `docs/DATA_IMPORT.md`; batch
  history and evidence in `docs/TU_COLLAPSE.md` (search it, it is a log).
- **Matching, lifting, repair, SDK/donor reuse, fleet batches, MWCC allocator laws, measured dead
  ends** → `docs/AGENT_REFERENCE.md` (contents at its top), `docs/FLEET.md`, `docs/MWCC_IDIOMS.md`.
- **Retail disassembly of a function** → `uv run tools/fzgx.py asm SYMBOL` (active split only).
- **Donor decomp source** → `uv run tools/donors_fetch.py SDK` (`state/sdkimports/donors.json`).
- **Upstream PR branch** → `tools/pr_branch.sh BASE BRANCH COMMIT...` builds and verifies it at
  its exact head, refuses fork-only files, pushes to the fork.
- **Upstream sync** → `tools/sync_upstream.sh`. This fork restructured `CLAUDE.md`/`AGENTS.md`:
  on a conflict there keep the fork's file and port upstream's new lines (the script writes them to
  `.fzgx/sync/*.upstream.diff`) into `docs/AGENT_REFERENCE.md` or, for owner rules, `CLAUDE.md`.

## Setup (once)

```sh
brew install ninja
git config core.hooksPath tools/hooks          # fzgx lint on every commit (CI runs it too)
# put the disc image in orig/ (RVZ/ISO), then:
uv run tools/prepare_orig.py --version GFZE01   # extracts targets, derives main.rel
python3 configure.py --version GFZE01 && ninja  # downloads dtk/objdiff/wibo/compilers on first run
uv run tools/fzgx.py sync                       # loads 7,308 functions into .fzgx/ledger.db
uv run tools/fzgx.py restore                    # (optional, FRESH ledger only) load state/ledger.json history;
                                                # on an existing ledger it reverts newer rows: run `fzgx sync` after
```

## Agent workflow

Rules that hold for everyone:

- Never commit anything from `orig/` or `build/`; never commit compilers.
- Never push except through the approved `main` publisher or the coordinating
  assistant's scoped local fork PR authorization in `AGENTS.md`. Matchers never
  push. Local policy changes must stay out of upstream PRs.
- Commit completed work before reporting it finished, including tooling, provenance,
  and dependent source changes required by generated matches. A working-tree hash
  check does not prove that an incomplete commit will build in CI.
- Never delete `build/` or `.fzgx/`. `.claude/settings.json` denies `rm -r`,
  `git clean/checkout/restore/reset/stash/rebase/push` and `ninja -t clean`
  for every agent in this repo. If the build looks broken, run
  `python3 configure.py && ninja build/GFZE01/ok` and report; do not "clean".
- Matchers edit only their own unit, and only through `write_unit`. Headers,
  names and splits belong to the librarian.
- No hardcoded addresses (`fzgx lint` A1/A2). Assembly only with the original-assembly evidence
  `docs/ASM_POLICY.md` requires (lint A3); matchers never add it.
- Symbols are addressed by name; the REL entry points `_prolog`/`_epilog`
  exist in every module and must be written `module:name` (e.g. `title:_epilog`).
- While a batch runs, never call `configure.py`, `ninja` or `dtk` by hand: go through
  `fzgx verify` or `oracle.build_lock()`. Two concurrent splits kill each other (exit 137)
  and a broken baseline makes a bisect blame every pending unit. Verification holds
  submit.lock then the build lock; after a failed incremental build it establishes a
  known-good baseline before bisection. Never wrap verify in another submit.lock.

## Layout

- `config/GFZE01/` — dtk config, per-module `symbols.txt`/`splits.txt`, `units.json` (generated units, read by `configure.py`).
- `src/dol/` and `src/rel/<module>/<tu>.c` — collapsed translation units (one source file per
  retail TU, compiled as one unit with zero `noprologue` blocks or pool primers). Functions in
  REL TUs stay delimited by `/* fzgx:begin NAME */ … /* fzgx:end NAME */` markers (tooling-owned;
  never hand-edit the markers) so matcher claims/submits can still address individual functions.
- `include/` — hand-owned shared interface headers (`include/game/`, `include/dol/`, `include/dolphin/`,
  `include/sofdec/`) plus generated per-TU headers under `include/rel/`.
- `tools/fzgx/` — ledger, carve, oracle, context, lint; `tools/linecrypt.py`, `tools/avlz.py`, `tools/prepare_orig.py`.
- `.fzgx/reports/` — per-batch reports (local, not committed, like SPEC.md); `state/ledger.json` — committed ledger snapshot.
