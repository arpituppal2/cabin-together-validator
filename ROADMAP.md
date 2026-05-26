# Roadmap

This roadmap covers the scoped public draft only. It does not cover the private
Cabin app, app assets, generated media, bundled resources, reports, or outreach
material.

## 0.1 Public Source Baseline

- Keep the package buildable with Swift Package Manager.
- Keep `CabinTogether` independent from private app resources.
- Maintain tests for deterministic shared state and public API behavior.
- Document local-first privacy and provenance boundaries.
- Publish only files listed in `docs/provenance.md`.

## 0.2 Native Validation Harness

- Extend the current command-line validator target beyond metadata and public
  API checks to cover package buildability, test execution, dependency-free
  operation, and source provenance.
- Emit machine-readable validation output that grant reviewers and downstream
  users can inspect.
- Keep all validation local by default.

## 0.3 Hardware-Aware Reports

- Add reproducible report templates for constrained Apple Silicon baselines,
  higher-memory Apple Silicon workstations, and physical GPU workstation
  fallbacks.
- Record build/test/runtime observations without transmitting source or user
  workspace data.
- Keep cloud GPU runs as historical pressure evidence only, not as the target
  deployment model.

## 0.4 Local Runtime Boundary Notes

- Document how local-first tools should expose workspace access, connector
  permissions, no-model fallback behavior, and hardware constraints.
- Add example policies that remain useful when no local model is running.
- Add failure-mode notes for memory pressure, unavailable models, and missing
  hardware acceleration.

## Non-Goals

- Publishing the whole Cabin app.
- Publishing bundled media, fonts, audio, video, datasets, or generated assets.
- Claiming broad adoption before public evidence exists.
- Claiming faculty sponsorship, vendor sponsorship, or grant acceptance before
  those are confirmed.
- Claiming unsupported hardware usage or exact current power draw without a
  fresh, shareable evidence capture.
