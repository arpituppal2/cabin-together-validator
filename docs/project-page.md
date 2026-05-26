# Project Page Draft

CabinTogether-CabinValidator is a scoped public Swift component for
local-first developer tooling. It is extracted from Cabin, a private native
macOS validation environment used to test local runtime behavior, privacy
boundaries, hardware limits, and AI-assisted workflows on user-controlled
machines.

The public component focuses on reusable, inspectable pieces:

- deterministic local shared-session primitives;
- privacy-aware runtime and workspace-boundary notes;
- no-model and offline fallback expectations;
- reproducible Swift build, test, and validator checks;
- provenance notes that separate public code from private app assets.

This project is not a hosted AI service and does not require cloud compute as
its operating model. It is intended for developers who want local-first
workflows where sensitive project context, files, prompts, and tool actions can
remain on the user's machine.

## Current Status

The repository is a pre-publication draft. The local draft includes an
Apache-2.0 license for the code-only Swift package, README, security notes,
governance notes, provenance notes, tests, and a validator CLI. Before public
submission or grant use, the placeholder public repository URL, project page,
funding endpoint, contact route, and final provenance review must be completed.

## Public Outputs Planned

- Public Swift package with Apache-2.0 licensing.
- Build and test instructions.
- `CabinValidator` CLI output for required-file and public API checks.
- Privacy, provenance, and security documentation.
- Hardware-aware local validation notes.
- Public progress updates for grants or sponsors that request reporting.

## What This Does Not Claim

This public component does not publish the full private Cabin app, app assets,
screenshots, reports, generated media, raw datasets, model files, fonts, audio,
video, Gmail threads, browser data, or private local paths. It does not claim
public adoption, institutional sponsorship, lab affiliation, or grant funding
until those facts are independently true.
