# Release Checklist

Use this before tagging a stable release or submitting a new grant application.

## Required

- `swift test` passes from a clean checkout.
- `LICENSE` is present and matches the intended code-only public scope.
- `README.md` states that Cabin is the private validation environment and that
  this repository is a scoped public component.
- `docs/provenance.md` lists every included source file.
- `THIRD_PARTY_NOTICES.md` confirms no app assets, generated media, datasets,
  fonts, audio, video, model files, screenshots, or private reports are
  included.
- `funding.json` is limited to intentional public grant-contact data.
- Public repository URL is real before any FOSS-gated submission uses it:
  `https://github.com/arpituppal2/cabin-together-validator`.

## Manual Review

- Search for local absolute paths.
- Search for private email threads, outreach text, screenshots, logs, or grant
  drafts.
- Search for asset/resource imports from the private app target.
- Confirm no third-party code was copied into `Sources/CabinTogether/`.
- Confirm all public claims match evidence in the repository or cited packet.

## Submission Blockers

Do not submit NLnet, FLOSS/fund, Open Source Endowment, Icculus, Alpha-Omega,
HeroDevs, OTF, or HRF applications using this repository unless:

- the license is visible in the public repository;
- build/test instructions work for a fresh reader;
- the funding destination and public contact details are intentional;
- route-specific claims match current repository evidence.
