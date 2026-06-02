---
name: gds-way-github-source-control
description: 'Apply GDS Way source-control and deployment standards on GitHub: storing source code (public-by-default, alphagov pattern), useful pull requests (small, single-purpose, screenshots for UI), READMEs that actually help, release notes and changelogs (Keep a Changelog, semver), licensing (MIT/Apache-2.0 for code, OGL for content), continuous delivery (every merge to main deployable, trunk-based with feature flags), GitHub Actions (pin to commit SHA, OIDC to cloud — no long-lived secrets, reusable workflows, least-privilege permissions), and publishing packages to npm/PyPI/GitHub Packages with provenance. Use this skill for ANY question about Git workflow, PR hygiene, branching strategy, GitHub Actions, releases, npm/PyPI publishing, README quality, licensing, or "how do we ship this safely?" — even if framed as a generic DevOps question.'
---

# gds-way-github-source-control

GDS Way standards for version control and deployments, applied to GitHub. The GDS Way is GDS Product Group's internal handbook; outside GDS, treat it as a benchmark and apply with judgement.

## Authoritative sources

- https://gds-way.digital.cabinet-office.gov.uk/standards/source-code/
- https://gds-way.digital.cabinet-office.gov.uk/standards/pull-requests.html
- https://gds-way.digital.cabinet-office.gov.uk/manuals/readme-guidance.html
- https://gds-way.digital.cabinet-office.gov.uk/manuals/release-notes.html
- https://gds-way.digital.cabinet-office.gov.uk/manuals/licensing.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/continuous-delivery.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/source-code/using-github-actions.html
- https://docs.github.com/ — GitHub product docs
- https://keepachangelog.com/ — changelog format

Check `last_reviewed_on` on each GDS Way page before quoting.

## Standards and the GitHub translation

### Storing source code

- **Public by default.** Open by default is the policy across UK government (Service Manual, point 6). Private only with a written reason (e.g. genuine security sensitivity, third-party code with restrictive licensing).
- Use the `alphagov/` org pattern as a model: one repo per deployable unit, monorepos only when the tight coupling is real.
- Add a `SECURITY.md` so security researchers know how to report (see `gds-way-azure-security` for `security.txt` too).

### Pull requests

- Small. Single-purpose. Title in the imperative ("Add cookie banner copy", not "added cookie banner copy").
- Description answers: **what**, **why**, **how to test**. Screenshots for any UI change.
- Use draft PRs while in progress; mark ready for review when ready.
- Branch protection on `main`: require PR, require status checks, require review, require linear history. Don't allow force-push.
- Reviewers: at least one human; CODEOWNERS file routes the right people automatically.

### READMEs

A good README answers, in order:

1. What is this and who is it for?
2. How do I run it locally? (the exact commands)
3. How is it deployed?
4. Where are the docs / ADRs?
5. How do I report a bug or contribute?
6. Who maintains it?

Stale READMEs are worse than no README. Date the "last updated" if the project changes rarely.

### Release notes and changelogs

- Follow [Keep a Changelog](https://keepachangelog.com/): `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`.
- Use [Semantic Versioning](https://semver.org/) for libraries. For services, calendar versioning (`2025.06.02`) is often clearer.
- For npm / PyPI publishes, generate release notes from PR titles via GitHub's auto-release-notes feature.

### Licensing

- **Code**: [MIT](https://opensource.org/licenses/MIT) or [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0). Apache-2.0 if patent grant matters.
- **Content/docs/data**: [Open Government Licence (OGL) v3](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
- `LICENSE` (or `LICENCE` — both spellings acceptable, GitHub recognises both) at the repo root. Mention the licence in the README.

### Continuous delivery

- Every merge to `main` should be deployable. "Deployable" doesn't always mean "deployed" — feature flags let you separate the two — but the option must exist.
- No long-running feature branches. If something's too big to ship in a week, slice it.
- A failed deploy must be reversible in minutes (re-deploy the previous image; don't `git revert` and re-build).

### GitHub Actions

- Pin actions to a **commit SHA**, not a tag. Tags are mutable; SHAs are not.
- Use **OIDC to authenticate to Azure/AWS/GCP** — no long-lived cloud credentials in GitHub secrets. The `azure/login@v2` action supports OIDC via `id-token: write`.
- Reusable workflows (`workflow_call`) and composite actions for cross-repo standardisation.
- Cache dependencies (`actions/cache`). Use matrix builds sparingly — they get expensive.
- `permissions:` block in every workflow — default to the minimum the job needs.
- Concurrency control (`concurrency:`) to avoid two deploys racing.

### Publishing packages

- npm: `npm publish --provenance` for [SLSA provenance attestation](https://docs.npmjs.com/generating-provenance-statements). Requires the publish to run from a GitHub Actions workflow with `id-token: write`.
- PyPI: trusted publishing via OIDC (no API tokens).
- GitHub Packages for internal-only packages.
- Tag the release in Git (`v1.2.3`); the workflow trigger should be `on: release: { types: [published] }`.

## Things to push back on

- "Let's force-push to main to clean up history." → No.
- "We'll add a CODEOWNERS file later." → Add it now; it costs nothing.
- "Long-lived `develop` branch with weekly merges to main." → That's not continuous delivery. Trunk-based with feature flags.
- "Store the deploy key in a GitHub secret." → Use OIDC.
- "Pin `actions/checkout@v4`." → Pin to the SHA.

## When to defer to another skill

- Code style, language choice, dependency hygiene, ADRs → `gds-way-github-development`
- Where the workflow actually deploys to (Azure resources) → `gds-way-azure-hosting`
- Secret scanning, vulnerability disclosure, SAST → `gds-way-azure-security`
