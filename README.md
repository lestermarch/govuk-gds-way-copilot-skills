# GDS Way — Copilot CLI Skills & Agent (Azure + GitHub)

A set of [GitHub Copilot CLI](https://github.com/github/copilot-cli) skills and a companion agent that apply the [GDS Way](https://gds-way.digital.cabinet-office.gov.uk/) — the Government Digital Service's internal engineering handbook — to UK public-sector services built on **Microsoft Azure** and **GitHub**.

> **Not an official GDS or Microsoft product.** The GDS Way is GDS Product Group's internal standard, AWS-shaped in places. This community resource translates its principles to an Azure + GitHub stack and surfaces the canonical GDS Way pages so Copilot stops paraphrasing them from memory.

## Companion project

For the **frontend / UX** side of building GOV.UK services (Design System components, patterns, content, accessibility, prototype kit), see the sibling project: [govuk-gds-copilot-skills](https://github.com/lestermarch/govuk-gds-copilot-skills). The two install side-by-side and the agents are deliberately separate so you can pick the right persona for the work.

## What's in here

### Agent

| File | Purpose |
|---|---|
| `agents/gds-engineering.agent.md` | "GDS Way Engineering Expert (Azure + GitHub)" persona. Standing context (Service Standard, Secure by Design, plain-English engineering culture), routing table to the skills, authoritative-source allow-list, and sensible defaults (IaC over portal, OIDC over secrets, managed identity over service principal, App Service before AKS). |

### Skills

Six skills, named by stack rather than by topic so they trigger precisely:

| Skill | Triggers on |
|---|---|
| `gds-way-github-development` | Programming-language choice, dependency hygiene, TDD, pair programming, breaking down work, browser support, frontend perf, ADRs, diagrams-as-code, threat modelling. |
| `gds-way-github-source-control` | Where source lives (public-by-default), PRs, READMEs, release notes, licensing, continuous delivery, GitHub Actions (OIDC, commit-SHA pinning), publishing packages with provenance. |
| `gds-way-azure-hosting` | App Service / Container Apps / AKS / Functions decisions, Bicep vs Terraform, DNS and gov.uk domains, Azure management-group + subscription topology, tagging, WAF (Front Door / App Gateway), web security baseline. |
| `gds-way-azure-observability` | Log Analytics, KQL, Application Insights, OpenTelemetry, distributed tracing, Azure Monitor alerts, PagerDuty/Opsgenie, SLOs/SLIs, error budgets. |
| `gds-way-azure-operations` | Risk registers, technical debt, third-party SaaS accounts, performance testing, GOV.UK Notify, user support, incident management, disaster recovery with Azure region pairs. |
| `gds-way-azure-security` | Azure RBAC, Entra PIM, Key Vault, managed identities, OIDC federated workload identities, secret scanning, CHECK pen tests, STRIDE threat modelling, `security.txt`, Secure by Design alignment. |

## Why "github-" and "azure-" prefixes?

The GDS Way itself is opinionated about *principles* (immutable infra, public-by-default, every-alert-actionable) but its tooling is heavily AWS-shaped because GDS runs on AWS. The wider UK public sector is multi-cloud — Azure, AWS and GCP are all in use across different departments and arm's-length bodies, often within the same organisation — and almost everyone uses GitHub. These skills:

- **Keep the GDS Way principles authoritative** — every skill cites the source GDS Way URL and reminds the model to check the page's `last_reviewed_on` date.
- **Translate the tooling** to Azure equivalents (Front Door + WAF, Bicep, Log Analytics, Key Vault, managed identities) and to GitHub conventions (Actions with OIDC, Dependabot, branch protection, commit-SHA pinning).

If you're on AWS or GCP, the principles transfer; the tooling doesn't. Fall back to the source GDS Way pages and substitute the cloud-native equivalents.

## Install

### macOS / Linux

```bash
git clone https://github.com/lestermarch/govuk-gds-way-copilot-skills.git
cd govuk-gds-way-copilot-skills
./install.sh
```

### Windows (PowerShell)

```powershell
git clone https://github.com/lestermarch/govuk-gds-way-copilot-skills.git
cd govuk-gds-way-copilot-skills
.\install.ps1
```

Both scripts copy the skills to `~/.copilot/skills/` and the agent file to `~/.copilot/agents/`. You can also copy the files manually if you prefer.

## Use

### As an agent (recommended for any backend / infra / ops work)

```bash
copilot --agent gds-engineering
```

Standing context — Service Standard, Secure by Design, plain-English engineering — applies to every turn.

### As skills only (no agent)

Just run `copilot` as normal. The skills are auto-discovered by their descriptions and will trigger on substantive engineering questions, for example:

- *"Set up GitHub Actions to deploy our Bicep templates to Azure without storing a service principal secret"* → `gds-way-azure-security` + `gds-way-github-source-control`
- *"What's the right SLO for a public-facing service handling benefit claims? We're using Application Insights"* → `gds-way-azure-observability`
- *"We need to decide between App Service, Container Apps and AKS for a Node.js API serving roughly 200 RPS"* → `gds-way-azure-hosting`

## How the skills and the agent fit together

Skills are **capabilities** — discovered on demand by description matching, used when the question fits. They work in any Copilot session, with or without the agent.

The agent is a **persona** — a system prompt, default model and tool allow-list that overlays *every* turn the moment you launch with `--agent gds-engineering`. The agent's job is deliberately thin: set standing context (mandatory cross-government frameworks, default stack assumptions), nudge the model to consult the skills rather than answer from memory, and lock fetches to authoritative sources (`gds-way.digital.cabinet-office.gov.uk`, `learn.microsoft.com/azure`, `docs.github.com`, `security.gov.uk`, `ncsc.gov.uk`).

This separation matters: substantive guidance lives in *one* place (the relevant skill), so we don't have to maintain it twice and the two can't drift.

## What's mandatory vs. what's a benchmark

The GDS Way itself is **only mandatory inside GDS Product Group**. The skills and agent are explicit about this — outside GDS, treat the GDS Way as an adoptable benchmark.

What *is* mandatory across UK government for any beta/live service:

- The [Service Standard](https://www.gov.uk/service-manual/service-standard)
- The [Technology Code of Practice](https://www.gov.uk/guidance/the-technology-code-of-practice)
- The cross-government [Secure by Design](https://www.security.gov.uk/guidance/secure-by-design/) framework
- UK GDPR / Data Protection Act 2018
- WCAG 2.2 AA (Public Sector Bodies Accessibility Regulations 2018)

The agent prompt surfaces this distinction.

## Authoritative sources

All skills and the agent point at:

- <https://gds-way.digital.cabinet-office.gov.uk/> — the GDS Way itself
- <https://github.com/alphagov/gds-way> — source repo (PRs welcome)
- <https://www.gov.uk/service-manual> and <https://www.gov.uk/guidance/the-technology-code-of-practice>
- <https://www.security.gov.uk/guidance/secure-by-design/> — Secure by Design
- <https://www.ncsc.gov.uk/> — NCSC cloud security principles
- <https://learn.microsoft.com/azure/> — Azure first-party docs
- <https://learn.microsoft.com/entra/> — Entra ID docs
- <https://docs.github.com/> — GitHub features
- <https://opentelemetry.io/> — vendor-neutral instrumentation
- <https://www.notifications.service.gov.uk/> — GOV.UK Notify

If a third-party blog post contradicts these, trust the source.

## Contributing

Issues and pull requests welcome. Please:

- Keep skill descriptions under the Copilot CLI ~1024-character limit — oversized descriptions are silently truncated by Copilot and trigger worse.
- Keep skill bodies focused on one part of the GDS Way. If a new topic doesn't fit cleanly, propose a new skill rather than bloating an old one.
- Cite GDS Way / Azure / GitHub URLs in skill bodies rather than paraphrasing.
- If you change a description, run a trigger-evaluation pass (see [`anthropics/skills`'s `skill-creator`](https://github.com/anthropics/skills)) and include the before/after scores in the PR.

## Code of Conduct

This project follows the [Microsoft Open Source Code of Conduct](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE).

## Acknowledgements

- The [Government Digital Service](https://www.gov.uk/government/organisations/government-digital-service) for the GDS Way, the Service Manual, and a couple of decades of opinionated, user-centred public-sector engineering.
- The [Anthropic skills project](https://github.com/anthropics/skills) for the skill format and the `skill-creator` workflow.
- The [GitHub Copilot CLI](https://github.com/github/copilot-cli) team for the agent + skill plumbing.
- Microsoft Learn for the Azure docs the skills lean on heavily.
