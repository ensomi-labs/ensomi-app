---
commit: e376342f9bc8df64a30e7fbc4c77a042042fce25
---

# Ensomi repository guidance

`project.yml` owns targets, build settings, and dependency versions; run `xcodegen generate` after changing it. Keep domain/service logic in `EnsomiCore`, shared SwiftUI in `EnsomiUI`, and platform wiring in `Apps`. Use observation only for view-consumed state; keep processing buffers and service internals outside observation tracking.
Validate changed behavior with focused tests (concrete state transitions, domain mapping, regression cases—not implementation mirrors or new test frameworks). Build commands live in [README.md](README.md).

## UI and UX

For user-facing changes, read [Design guidelines](docs/design-guidelines.md) and Apple HIG first. Apply platform conventions to navigation, settings, controls, accessibility, and layout; keep intentional gameplay presentation distinct from app chrome. Verify API availability against `project.yml`, inspect affected screens, and report any UI checks that could not run. Keep UI/UX decisions in `docs/design-guidelines.md` and service/domain contracts in `docs/architecture.md`.

## macOS builds and installation

- Build, test, and install with `Tools/mac.sh` (not `xcodebuild` directly); outputs stay under `.build/xcode/` (`Tools/mac.sh help` lists commands). `test` and `build dev|ios|cli|release` share the Debug `dev` cache with a build lock.
- `install` builds the `play` channel (Debug with `-O` and WMO), refuses while running (never quits it), replaces `/Applications/EnsomiMac.app`, keeps one rollback zip (`Tools/mac.sh rollback`), and records the commit (`-modified` if dirty or local runtime).
- Keep bundle ID `io.ensomi.mac` and Debug signing. Permission-sensitive runs must launch `/Applications/EnsomiMac.app` only—never a build product or older copy. Install Release only after configuring a stable signing identity; side-by-side channels need distinct names and bundle IDs.
- End every build task with `Tools/mac.sh clean` and report `Tools/mac.sh status`. After a merge or pin change on `dev/swift`, an agent may run `Tools/mac.sh install` once the human quits the app; otherwise report `STALE` (sources changed since installed commit) and `MODIFIED` (built from dirty tree or local runtime). Put review renders/screenshots in `artifacts/renders/<topic>/`, never `.build/`.
- Before capture permissions, remove stale app copies listed by `status` (`clean` removes `.build/xcode/`; human decides the rest). To reset capture access: `tccutil reset ScreenCapture io.ensomi.mac`, launch installed app, and re-grant.

## Documentation & Skills

Keep durable product contracts in [docs/architecture.md](docs/architecture.md), pin baseline commit in authored Markdown frontmatter (`metadata.commit` for skills), write one clearly named doc by default, separate current behavior from proposals/plans, and exclude private fixtures, local paths, run reports, and generated artifacts. Product docs must remain self-contained.

| Task | Skill |
| --- | --- |
| Docs, comments, and prose cleanup | [App prose](.agents/skills/ensomi-app-prose/SKILL.md) |
| Dead code, redundancy, and observation audits | [App simplifications](.agents/skills/ensomi-app-find-simplifications/SKILL.md) |
| Final checks and publication | [App pre-push checks](.agents/skills/ensomi-app-pre-push-checks/SKILL.md) |

## Facts shared with other Ensomi repositories

Shared facts (released model files, revision, license, versions/pins, protocol messages, generation rules) are defined in ensomi-model's [`docs/ecosystem.md`](https://github.com/ensomi-labs/ensomi-model/blob/main/docs/ecosystem.md). Before changing one, follow ensomi-model's [`ensomi-cross-repo-changes`](https://github.com/ensomi-labs/ensomi-model/blob/main/.agents/skills/ensomi-cross-repo-changes/SKILL.md) skill.
