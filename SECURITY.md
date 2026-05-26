# Security Policy

## Supported Versions

This project is a pre-publication draft. Security fixes apply to the draft
source tree until a public repository and versioned releases exist.

## Reporting A Vulnerability

Do not include secrets, private project files, private screenshots, access
tokens, or personal data in reports.

Security contact: `arpituppal2@gmail.com`

If a public repository is created later, prefer using the repository's
published security-advisory or private-reporting workflow when available.

## Security Scope

In scope:

- Codable/Sendable model issues that could corrupt shared state.
- Public examples that accidentally encourage unsafe data sharing.
- Report or validation behavior added later that exposes private paths.

Out of scope:

- The private Cabin app.
- Private assets, screenshots, render outputs, and grant campaign files.
- Third-party apps validated by future validator tooling.

## Local Data Boundary

Public examples should operate on synthetic data and should not upload files,
submit forms, create accounts, or transmit project data.
