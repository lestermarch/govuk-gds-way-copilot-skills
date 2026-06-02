---
name: gds-way-azure-operations
description: 'Apply GDS Way operating-a-service standards on Azure. Covers risk registers (reviewed quarterly with the service owner, not filed), tracking technical debt with cost-of-delay, managing third-party SaaS accounts (shared mailboxes, named owners, break-glass, Entra SSO), performance testing with realistic traffic shape (k6, Azure Load Testing), sending email via GOV.UK Notify (the default — do not roll your own SMTP), supporting the support team (read access to logs, runbooks, escalation paths), incident management (declare early, roles defined, blameless reviews, PagerDuty/Opsgenie paging), and disaster recovery (RTO/RPO agreed with service owner, Azure region-pair UK South/UK West, ASR, geo-replication — and actually tested). Use this skill for ANY question about running a service in production: incidents, on-call, runbooks, DR testing, GOV.UK Notify, third-party accounts, technical-debt management, or "what should happen when X breaks?".'
---

# gds-way-azure-operations

GDS Way standards for operating a service in live, applied to Azure. Sibling to `gds-way-azure-observability` (which covers *seeing* the service) — this skill covers *running* it.

## Authoritative sources

- https://gds-way.digital.cabinet-office.gov.uk/standards/understanding-risks.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/technical-debt.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/accounts-with-third-parties.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/performance-testing.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/sending-email.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/user-support.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/incident-management.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/disaster-recovery.html
- https://www.notifications.service.gov.uk/ — GOV.UK Notify
- https://www.gov.uk/service-manual/technology/test-your-services-performance — Service Manual performance testing

Check `last_reviewed_on` on each GDS Way page before quoting.

## Understand the risks

- Keep a **risk register** alongside the code — Markdown in `docs/risks/` is fine; the format matters less than the review cadence.
- For each risk: description, likelihood, impact, mitigation, owner, review date.
- Review at least quarterly *with the service owner*, not just engineers. A risk no-one's looked at in six months is filed, not managed.
- New significant risk → ADR (see `gds-way-github-development`) so the decision-trail is durable.

## Track technical debt

- Visible backlog, separate label (`tech-debt`) in GitHub Issues.
- Each item has a **cost of delay** — even a rough "this slows feature work by X / risks Y outage / costs £Z/month extra" beats nothing.
- Allocate capacity each sprint. The GDS Way norm is ~20%, but choose what fits.
- "We'll do it after the launch" usually means "we'll never do it." Schedule it.

## Third-party service accounts

- One **shared mailbox** per service for every SaaS account — `apply-for-x-team@digital.cabinet-office.gov.uk` style — not a personal account. People leave; mailboxes don't.
- **Named owner** for every subscription. Audit annually.
- **Break-glass procedure**: how do we recover access if the owner is on leave and the mailbox is locked? Document it.
- Prefer **SSO via Entra ID** for everything that supports it (most do). SCIM provisioning where available.

## Performance testing

- Test the **shape of real traffic** — peaks, ramps, geographic distribution — not a flat steady-state.
- Test in an environment that's **production-shaped** (same SKUs, same scaling rules) — preprod, never prod.
- Tools: **k6** (open source, scripted in JS, runs in GitHub Actions), **Azure Load Testing** (managed, integrates with App Insights for end-to-end telemetry).
- Test before any major launch and before any major architecture change. Capture results in the repo; trend them over time.

## Sending email

- **GOV.UK Notify is the default.** Free for central-government bodies; reliable; has templating, scheduling, and reply-handling built in. Don't roll your own SMTP unless you have a written reason.
- For Azure-native send (e.g. system-internal alerts): **Azure Communication Services Email** is acceptable; **SendGrid** is the historical default but Microsoft is sunsetting first-party SendGrid.
- Always send from a real, monitored address. Set up SPF, DKIM, DMARC properly — easy on Notify, more work elsewhere.

## User support

- The support team are a first-class user of your service. They need:
  - **Read access to logs** (Log Analytics reader on the relevant workspace).
  - A **runbook** for the top 10 user-reported issues — what to check, what to escalate.
  - A **clear escalation path** — not "ping #channel and hope".
- Surface support metrics (tickets/week, time-to-resolution, repeat issues) on the same dashboard as engineering metrics. They're the same picture.

## Incident management

### Principles

- **Declare early.** False alarms are cheap; missed incidents are expensive.
- **Roles matter**: Incident Lead, Communications, Tech Lead. One person can wear two hats; don't try to wear all three.
- **Blameless post-incident reviews.** What happened, what surprised us, what would we change. Not "who screwed up."

### On Azure

- Use **PagerDuty / Opsgenie** for paging (set up in `gds-way-azure-observability`).
- A dedicated **#incident-<service>** Slack/Teams channel per incident, archived afterwards.
- Status page: GOV.UK services often use [statuspage.io](https://statuspage.io) or a simple `status.<service>.service.gov.uk` page.
- Post-incident review template lives in the repo (`docs/post-incident-reviews/`). Publish them internally; redact and publish externally where appropriate.

## Disaster recovery

- Agree **RTO** (recovery time objective) and **RPO** (recovery point objective) **with the service owner**. Engineering picks the *how*; the service owner picks the *how-much-downtime/data-loss-is-acceptable*.
- On Azure:
  - **Region pair**: UK South ↔ UK West for resilience. Some Azure services replicate automatically (geo-redundant storage); most don't.
  - Use **Azure Site Recovery** for VM/AKS workloads; **geo-redundant storage** + **Azure SQL geo-replication** for data; **Front Door** for cross-region failover.
- **Test the DR plan** — at minimum, an annual tabletop; ideally, an actual failover. A plan that's never been exercised is not a plan.

## Things to push back on

- "We'll add the runbook after launch." → No. Launching without a runbook means the on-call has no chance.
- "Use my personal Gmail to register the SaaS account." → No. Shared mailbox.
- "DR? We have backups." → Backups are not DR. RTO/RPO + tested failover.
- "Send the welcome email from our app's SMTP." → Use Notify.
- "Tech debt? We'll get to it." → Schedule it. Otherwise you won't.

## When to defer to another skill

- Logs/metrics/alerts/SLOs → `gds-way-azure-observability`
- The hosting topology DR plans against → `gds-way-azure-hosting`
- Secret/credential rotation, pen testing, vuln disclosure → `gds-way-azure-security`
- The CD pipeline that ships fixes during an incident → `gds-way-github-source-control`
