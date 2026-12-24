# OldTube

A personal YouTube player in its own pixel-art look, for the user's own **iPad 3** (A5X, 32-bit armv7, 1 GB RAM, iOS
9.3.6, jailbroken).
Objective-C and UIKit, built on Linux with Theos, installed over USB. No store.

## Start here

1. This file: rules and commands.
2. [docs/handoff.md](docs/handoff.md): where we are, how to start on the PC with the iPad, decisions.
3. [docs/plan.md](docs/plan.md): milestones and tasks. **Its checkboxes are the record of progress.**

Before changing the player, the build or anything that talks to YouTube: [docs/edge-cases.md](docs/edge-cases.md).

When needed: [docs/device-checklist.md](docs/device-checklist.md) (what was seen working on the iPad),
[docs/design.md](docs/design.md) (the look, and what is decided about it) and
[docs/ipa-analysis.md](docs/ipa-analysis.md) (how YTNine, YouTube and ytm-rs work, and what we took from them).

## Commands

- `make -C Tests`: core tests, on Linux. Run before every commit.
- `THEOS=~/theos make clean package`: builds `packages/*.ipa`. Check that the new version's file is there.
- `idevicesyslog --syslog-relay -m 'OT '`: the app's log, over USB.
- `ideviceinstaller install packages/io.github.hery21.oldtube_<version>.ipa`: installs over USB.

## Rules

- **Test first:** failing test, least code that passes, refactor, commit. A bug fix starts with a test that
  reproduces it.
- **Core and app:** logic goes in `Sources/Core` (Foundation only, tested on Linux). `Sources/App` stays thin and is
  checked on the iPad. Core code must also work without ARC, blocks or subscripts: see "Core rules" in the plan.
- **Ponytail:** the least code that fully works. Platform features first, no dependencies, nothing speculative.
- **Conventions:** follow best practice and Apple's Objective-C naming, match the code around you, and format by
  `.clang-format`. Clear names before comments; a comment says why, not what.
- **Commits:** often, each time one behaviour is done. Small, with a meaningful message: `feat:`, `fix:`, `refactor:`,
  `test:` or `docs:`.
- **Be exact about proof:** say "built and tested" or "seen working on the iPad", never one for the other.
- **YouTube says no:** ask once, then use its embedded player. No PoToken, cookies, other clients or repeated tries.
- **Nothing is removed on a guess:** first find out, from the log or the user, which part is in use.
- **Clean room:** no code, assets, credentials or endpoints from the IPAs. ytm-rs is GPL-3.0: learn from it, do not
  copy it.
- **This repository is public:** no device IDs, IP addresses, stream URLs, cookies, logs with any of these, or IPAs
  that are not ours.

## Ending a session

In the last commit: tick finished tasks in the plan, update "Now" and add a line to "Sessions" in the handoff, mark what
was seen on the iPad in the checklist, and add new pitfalls to the edge cases. Then push. A task is ticked only when its "done when" is true.
