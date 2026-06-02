---
name: gds-way-azure-hosting
description: 'Apply GDS Way hosting and infrastructure standards on Microsoft Azure. The GDS Way is AWS-shaped; this skill translates principles to Azure equivalents. Covers choosing a hosting model (App Service vs Container Apps vs AKS vs Functions — pick the highest level that fits), DNS and gov.uk subdomains via Azure DNS, configuration management with Bicep or Terraform (no portal clicks), Azure subscription and management-group topology (the GDS Way "AWS account model" → per-environment subscriptions), required tags (Owner, Environment, CostCentre, Workload, ManagedBy), web application firewall via Azure Front Door or Application Gateway WAF v2, and the web security baseline (TLS 1.2+, HSTS, CSP, secure cookies). Use this skill for ANY question about deploying a UK public-sector service on Azure — App Service vs Container Apps decisions, Bicep vs Terraform, subscription topology, custom .gov.uk domains, or WAF configuration.'
---

# gds-way-azure-hosting

GDS Way hosting standards, translated for Azure. The GDS Way is heavily AWS-shaped because GDS runs on AWS; this skill applies the same *principles* (immutable infra, environment isolation, tagging, WAF in front, secure by design) using Azure primitives.

If you're not on Azure, fall back to the source GDS Way pages directly — the principles transfer, the services don't.

## Authoritative sources

- https://gds-way.digital.cabinet-office.gov.uk/standards/hosting.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/dns-hosting.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/configuration-management.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/web-application-firewall.html
- https://gds-way.digital.cabinet-office.gov.uk/manuals/security-overview-for-websites.html
- https://www.security.gov.uk/guidance/secure-by-design/ — cross-government Secure by Design (mandatory for beta/live)
- https://learn.microsoft.com/azure/ — Azure docs
- https://learn.microsoft.com/azure/cloud-adoption-framework/ — Azure CAF (the Azure equivalent of an opinionated reference architecture)
- https://www.gov.uk/apply-for-and-manage-a-gov-uk-domain-name — gov.uk domain process

Check `last_reviewed_on` on each GDS Way page before quoting.

## Choosing a hosting model

GDS Way's principle: **pick the highest level of abstraction that fits the workload.** Don't run a VM if a container will do; don't run a container if Functions will do.

| Workload shape | Recommended Azure service |
|---|---|
| Web app or API, predictable traffic, no special runtime | **Azure App Service** (Linux, container or built-in stack) |
| Container workload, scale-to-zero, KEDA-driven scaling, microservices | **Azure Container Apps** |
| Container workload needing full Kubernetes (multi-team platform, complex networking) | **AKS** — only when the complexity is justified |
| Event-driven, short-lived, sub-second | **Azure Functions** (Flex Consumption or EP plan) |
| Static site (the front of a service-pattern Jamstack) | **Azure Static Web Apps** |
| Legacy `.NET Framework` / Windows-only | **App Service (Windows)** with a migration plan |

Push back on "let's use AKS" until you've ruled out App Service and Container Apps. AKS is operationally expensive.

## DNS and domains

- Public-facing services live on a `*.service.gov.uk` subdomain. Apply via [the gov.uk domain request process](https://www.gov.uk/apply-for-and-manage-a-gov-uk-domain-name).
- Manage DNS in **Azure DNS** (or your existing registrar if it's already there) — never in the portal manually; declare zones and records in Bicep/Terraform.
- Use **DNSSEC** for any new zone.
- For HTTPS, use **App Service managed certificates** or **Key Vault certificates** with auto-renewal; never check certs into source.

## Configuration management — Infrastructure as Code

GDS Way is firm: **no clicking in the portal.** Everything that defines infrastructure goes in version control, reviewed in PRs.

- **Bicep** for Azure-only estates — first-party, no state file to manage, simpler than Terraform for the Azure case.
- **Terraform** for multi-cloud, or when the team already knows it well. Use a remote backend (Azure Storage with state locking).
- Either way: deploy via GitHub Actions using **OIDC federated credentials** (see `gds-way-github-source-control`). No service principal secrets in GitHub.
- One Bicep/Terraform module per logical component. Compose at the environment level.

## Subscription and management-group topology

The GDS Way's "AWS account model" maps onto **Azure subscriptions** (per-environment, per-workload isolation) under a **management-group hierarchy** for shared policy.

Minimum sensible topology:

```
Tenant
└── Root MG
    ├── Platform MG          (shared services: networking hub, monitoring, identity)
    │    └── platform-prod subscription
    └── Workloads MG         (one MG per programme / business unit)
         └── <service> MG
              ├── <service>-prod subscription
              ├── <service>-preprod subscription
              └── <service>-dev subscription
```

Apply **Azure Policy** at the MG level: required tags, allowed regions (UK South + UK West for resilience; UK only for data residency), deny public IPs by default, require diagnostic settings on everything.

## Tagging

Minimum tag set on every resource, enforced by Azure Policy:

| Tag | Example | Purpose |
|---|---|---|
| `Owner` | `apply-for-x-team@digital.cabinet-office.gov.uk` | Who to call |
| `Environment` | `prod` / `preprod` / `dev` | Filter cost and access |
| `CostCentre` | `CC-12345` | Finance |
| `Workload` | `apply-for-x` | Group by service |
| `ManagedBy` | `bicep` / `terraform` / `manual` | Anything tagged `manual` is a bug to fix |
| `DataClassification` | `OFFICIAL` / `OFFICIAL-SENSITIVE` | Drives policy |

## Web Application Firewall

GDS Way: **a WAF in front of everything public.** On Azure:

- **Azure Front Door Standard/Premium with WAF policy** — recommended default. Global anycast, OWASP rule set, bot protection (Premium), TLS termination at the edge.
- **Application Gateway WAF v2** — when you need regional, VNet-integrated WAF (e.g. private origins inside a VNet).
- **Don't** rely on App Service Access Restrictions alone — they're an IP allow-list, not a WAF.
- Enable the OWASP managed rule set (3.2 or later) and the Microsoft bot manager rules. Log to Log Analytics (see `gds-way-azure-observability`).

## Web security baseline

Every public-facing site/app:

- TLS 1.2 minimum; prefer 1.3. Disable TLS 1.0/1.1.
- HSTS with a long max-age, `includeSubDomains`, `preload` once you're confident.
- CSP — start in report-only, tighten over time. Watch out for GOV.UK Frontend's support-detection inline script (needs a nonce — see `gds-implementation`).
- Secure cookies: `Secure`, `HttpOnly`, `SameSite=Lax` (or `Strict` for session cookies).
- `X-Content-Type-Options: nosniff`. `Referrer-Policy: strict-origin-when-cross-origin`.
- No secrets in URLs. No PII in logs.

## Things to push back on

- "Let's just click it in the portal to test." → It's a one-way door. Bicep/Terraform from the start.
- "We don't need a WAF for an internal app." → If it's on the public internet, it needs a WAF.
- "One subscription for everything, separated by resource group." → No blast-radius isolation. Per-env subscriptions.
- "We'll add tags later." → Policy denies untagged resources. Add them in the IaC.
- "Let's use AKS." → Why? Have you ruled out App Service and Container Apps?

## When to defer to another skill

- Logs, metrics, dashboards, alerts, SLOs → `gds-way-azure-observability`
- Incident response, on-call, DR drills → `gds-way-azure-operations`
- Identity, secrets, Key Vault, RBAC, threat modelling → `gds-way-azure-security`
- The actual deploy pipeline (Actions YAML) → `gds-way-github-source-control`
