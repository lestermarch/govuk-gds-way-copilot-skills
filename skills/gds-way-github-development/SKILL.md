---
name: gds-way-github-development
description: 'Apply GDS Way software-development standards on GitHub: choosing a programming language, naming products, managing third-party dependencies (Dependabot, lockfiles, supply-chain risk, pinning Actions to commit SHAs), test-driven development, pair programming with Co-authored-by trailers, breaking work into shippable slices, browser support, frontend performance budgets, Architecture Decision Records in /docs/adr/, diagrams as code (Mermaid, Structurizr), and STRIDE threat modelling. Use this skill for ANY question about engineering practice, code style, language choice, testing approach, dependency hygiene, ADRs, or "is this the right way to build it?" — even when framed as a generic best-practice question rather than a GDS-flavoured one. The GDS Way is GDS Product Group internal standard; outside GDS, treat as an adoptable benchmark not policy.'
---

# gds-way-github-development

Apply the [GDS Way](https://gds-way.digital.cabinet-office.gov.uk/) software-development standards to a project hosted on GitHub. The GDS Way is the GDS Product Group's internal engineering handbook; outside GDS, treat it as a benchmark that other UK public-sector teams can adopt — not as policy you're obliged to follow.

## Authoritative sources

- https://gds-way.digital.cabinet-office.gov.uk/ — the GDS Way site
- https://github.com/alphagov/gds-way — the source repo (PRs welcome)
- https://www.gov.uk/service-manual — the broader Service Manual (applies outside GDS too)
- https://www.gov.uk/guidance/the-technology-code-of-practice — Technology Code of Practice (cross-government)
- https://docs.github.com/ — GitHub features referenced below

## Check the `last_reviewed_on` date

Every GDS Way page has `last_reviewed_on` and `review_in` in its frontmatter. Before quoting a page as current, fetch the URL and surface the review date to the user — guidance over a year stale should be flagged.

## Core standards and how to apply them on GitHub

### Choosing a programming language

- GDS Way: pick a language the team can support, with a healthy ecosystem and a clear style guide. GDS uses Ruby, Python, JavaScript/TypeScript, and increasingly Go.
- On GitHub: declare the language clearly in the README, pin a version with `.tool-versions` / `.nvmrc` / `runtime.txt` and use GitHub Actions runners that match. Don't introduce a new language without a written rationale (an ADR is the obvious home).

### Naming software products

- Lowercase, hyphenated, descriptive of what it does. Repo name = product name where possible. Avoid cute names; future maintainers will thank you.

### Managing dependencies

- Enable **Dependabot** version updates AND security updates (`.github/dependabot.yml`).
- Commit lockfiles (`package-lock.json`, `Gemfile.lock`, `go.sum`, `requirements.txt` with hashes via `pip-tools`).
- Pin GitHub Actions to a commit SHA, not a floating tag — supply-chain attacks via mutable tags are real.
- Review the dependency tree at least quarterly; remove what you no longer use.

### Test-driven development

- Write the failing test first. Then the smallest code that makes it pass. Then refactor.
- On GitHub: tests run on every PR via GitHub Actions; PRs cannot be merged if checks fail (require status checks in branch protection rules). Coverage as a number is not a target — coverage of the risky paths is.

### Pair programming

- The default mode of work in many GDS teams. GitHub supports this directly: `Co-authored-by:` trailers in commit messages give both pairs credit. Encourage them.

### Breaking down work

- Stories should be small enough to ship in a day or two. Use GitHub Issues / Projects to slice work; resist tickets that say "build X" with no acceptance criteria.

### Browser support

- Follow GOV.UK Frontend's browser support matrix unless you have a reason not to. CI should run a Playwright/Cypress check against at least one evergreen browser per major engine.

### Frontend performance

- Real-User Monitoring matters more than synthetic. Budget for total page weight, JS bytes, LCP, INP. Surface budgets in CI (Lighthouse CI or similar GitHub Action).

### Architecture Decision Records

- Keep ADRs in `docs/adr/` as numbered Markdown files (`0001-use-postgres.md`). Use Michael Nygard's template: context, decision, consequences. ADRs are append-only — superseded ones link to the new ADR rather than being deleted.

### Diagrams as code

- Prefer **Mermaid** for diagrams that live alongside code — GitHub renders Mermaid in Markdown natively. Use [Structurizr DSL](https://structurizr.com/) for C4 architecture diagrams. Avoid binary `.drawio` / `.vsdx` files that can't be diffed.

### Threat modelling

- Run a STRIDE workshop at the start of any new component. Capture the model in the repo (Markdown + Mermaid). Re-visit when the architecture changes materially.

## Things to push back on

- "We'll add tests later." → No. Tests are how you know it works.
- "Let's pin Actions to `@main`." → No. Pin to a commit SHA.
- "The ADR is overkill, I'll just put it in Slack." → Slack is not durable. Future maintainers need the *why*.
- "We don't need Dependabot, we'll patch manually." → You won't. Enable it.

## When to defer to another skill

- Hosting / IaC / Azure-specific deployment → `gds-way-azure-hosting`
- Source-control workflow, PRs, release notes, GitHub Actions specifics → `gds-way-github-source-control`
- Logs/metrics/alerts → `gds-way-azure-observability`
- Threat-model output that needs hardening → `gds-way-azure-security`
- Anything about the GOV.UK Design System UI → `gds-styles` / `gds-components` / `gds-patterns`
