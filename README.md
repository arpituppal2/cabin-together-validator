# CabinTogether + CabinValidator

CabinTogether + CabinValidator is an early public Swift package extracted
from Cabin, a native local-first macOS/Apple Silicon project.

This package currently includes the `CabinTogether` Swift library. Cabin remains
the private validation app and proof environment. This directory is not a
publication of the full Cabin app, bundled resources, generated media, reports,
datasets, or outreach material.

## Status

Early public package for grant review and component hardening. APIs and package
layout may change. The package includes a code-only Apache-2.0 license for the
scoped public component; this does not license the private Cabin app.

## Included

- `Sources/CabinTogether/`: reusable Swift primitives for deterministic shared
  sessions, participant state, messaging, readiness gates, and lightweight
  shared activities.
- `Sources/CabinValidator/`: sanitized local validator CLI for this public
  draft. It checks required metadata files and public API behavior without
  touching private Cabin resources.
- `Tests/CabinTogetherTests/`: minimal public API and determinism tests.
- `docs/privacy.md`: local-first data-boundary notes.
- `docs/provenance.md`: what is and is not covered by this draft.
- `docs/project-page.md`: short public project-page copy for grant reviewers
  and repository landing pages.
- `docs/hardware-justification.md`: bounded physical-hardware justification
  for local validation work.
- `funding.json`: public funding manifest for grant discovery.
- `docs/funding-plan.md`: support plan and safe funding boundaries.
- `ROADMAP.md`: staged public-component roadmap.
- `RELEASE_CHECKLIST.md`: checks required before public release or grant use.

## Excluded

- Private Cabin app source.
- App resources, audio, videos, fonts, screenshots, reports, and generated
  media.
- `.research/`, `.build/`, local paths, and grant/outreach drafts.
- Placeholder funding manifests or payment details.
- Any third-party assets or datasets without explicit redistribution clearance.

## Requirements

- macOS 14 or newer.
- Swift toolchain compatible with Swift package tools version 6.0 or newer.

## Build

```bash
swift build
```

## Test

```bash
swift test
```

## Validate

```bash
swift run CabinValidator
swift run CabinValidator --json
```

Latest local validation on 2026-05-25:

- `swift test` passed with three Swift Testing tests covering seat
  normalization/sorting, shared-game gating, and deterministic seeded random
  output.
- `swift run CabinValidator --json` passed with required-file checks and public
  API behavior checks.

## License

The scoped public component draft includes an Apache-2.0 `LICENSE` for the
code-only Swift package in this directory.

The license should not be interpreted as covering the private Cabin app, app
assets, datasets, screenshots, reports, generated media, model files, fonts,
audio, video, or third-party materials unless those items are explicitly listed
in provenance/notice files.
