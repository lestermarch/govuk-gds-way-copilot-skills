---
name: gds-way-azure-security
description: 'Apply GDS Way security standards on Azure, aligned with the mandatory cross-government Secure by Design framework. Covers principle of least privilege (Azure RBAC, custom roles, just-in-time access via Entra PIM, Entra groups for assignments, no standing privileged access in prod), storing credentials (Key Vault with RBAC mode and soft-delete, managed identities so apps NEVER hold credentials, OIDC federated workload identities for GitHub Actions, Key Vault references in App Service config, no .env files in repos), secret auditing (GitHub secret scanning with push protection, Defender for Cloud, gitleaks in CI), penetration testing (CHECK-approved, annual minimum), STRIDE threat modelling captured in the repo, and vulnerability disclosure via /.well-known/security.txt and SECURITY.md. Use this skill for ANY question about Azure RBAC, Entra ID, Key Vault, managed identities, OIDC federation, secret rotation, pen testing, threat modelling, security.txt, or Secure by Design alignment.'
---

# gds-way-azure-security

GDS Way security standards (which are mostly principles), applied to Azure, aligned with the cross-government [Secure by Design](https://www.security.gov.uk/guidance/secure-by-design/) framework — which is **mandatory for any service in beta or live**, not optional.

This is a cross-cutting skill: security touches every other `gds-way-*` skill. Don't assume the others have it covered.

## Authoritative sources

- https://gds-way.digital.cabinet-office.gov.uk/standards/principle-least-access.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/secrets-acl.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/storing-credentials.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/secrets-auditing.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/how-to-do-penetration-tests.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/threat-modelling.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/vulnerability-disclosure.html
- https://www.security.gov.uk/guidance/secure-by-design/ — cross-government policy (mandatory)
- https://www.ncsc.gov.uk/collection/cloud — NCSC cloud security principles
- https://learn.microsoft.com/azure/security/ — Microsoft Azure security docs
- https://learn.microsoft.com/entra/identity/role-based-access-control/best-practices

Check `last_reviewed_on` on each GDS Way page before quoting.

## Principle of least privilege

### What good looks like

- **No standing privileged access in production.** Privileged Identity Management (PIM) grants access just-in-time, with approval, for a fixed window.
- **Custom RBAC roles** rather than `Owner`/`Contributor` where built-ins are too broad. Scope at the resource-group level by default.
- **Separate identities for separate purposes.** A pipeline identity ≠ a human identity ≠ a workload identity.

### On Azure

- Use **Entra ID groups** to grant role assignments — never assign directly to a user account. Group membership is auditable; one-off assignments aren't.
- **PIM for elevated roles** (`Owner`, `User Access Administrator`, anything that can grant access). Set max activation duration to hours, not days. Require MFA + approval.
- **Conditional Access** policies: enforce MFA, block legacy auth, require compliant devices for admin actions.
- Review with `Get-AzRoleAssignment` / Azure Resource Graph quarterly — surface as a Workbook in the same observability workspace.

## Storing credentials and secrets

### The rules

1. **Apps don't hold credentials.** Use **managed identities** (system-assigned for single-resource, user-assigned for shared) and let Azure handle the auth.
2. **Pipelines don't hold credentials either.** Use **federated workload identities** so GitHub Actions authenticates to Azure via OIDC — no service principal secret stored in GitHub.
3. **Secrets that genuinely have to exist** (third-party API keys, legacy systems) live in **Azure Key Vault**.
4. **App Service / Container Apps configuration uses Key Vault references** — never paste a secret into the configuration blade. The reference syntax is `@Microsoft.KeyVault(...)`.
5. **No `.env` in source control.** Ever. `.env.example` with placeholders, real `.env` in `.gitignore`.
6. **Rotation** — automatic where possible (Key Vault rotation policies for storage account keys, etc.); documented runbook where manual.

### Key Vault setup

- One Key Vault per environment per workload (blast-radius separation).
- **Azure RBAC** mode, not access policies (the legacy model).
- **Soft-delete + purge protection ON** — accidental deletion is otherwise unrecoverable.
- **Private endpoint** for vaults holding production secrets.

## Secret auditing

- **GitHub secret scanning** on every repo (push protection ON for orgs that support it).
- **Defender for Cloud** Secret Scanning surfaces secrets across Azure resources.
- **gitleaks** or similar in CI as defence-in-depth.
- Regular sweeps of:
  - Application logs (no PII, no tokens — see `gds-way-azure-observability`)
  - Bicep/Terraform outputs (use `sensitive: true`)
  - Storage accounts (any container marked public is a finding)
- If a secret leaks: rotate first, investigate second. Order matters.

## Penetration testing

- **At least annually** for any beta/live public-facing service. More often if architecture changes materially.
- Use a **CHECK-approved tester** (NCSC scheme) via the [crown commercial pen-test framework](https://www.crowncommercial.gov.uk/agreements/RM3764.3) or your department's procurement equivalent.
- **Scope and rules of engagement** documented in writing — what's in, what's out, what the tester does if they find a critical issue mid-test.
- Findings go into the risk register (see `gds-way-azure-operations`) and a remediation plan with owners and dates.

## Threat modelling

- **STRIDE** workshop at the start of any new component and when the architecture changes. Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege.
- Output: a Markdown doc in the repo (`docs/threat-models/`) with a Mermaid data-flow diagram and a table of threats + mitigations.
- Re-visit at least annually or when the data-flow changes.

## Vulnerability disclosure

- Publish a **`/.well-known/security.txt`** on every public service. Minimum:

```
Contact: mailto:security@<your-service>.service.gov.uk
Expires: 2027-01-01T00:00:00.000Z
Preferred-Languages: en
Policy: https://<your-service>.service.gov.uk/.well-known/security-policy
```

- A **`SECURITY.md`** in the GitHub repo too, pointing to the same contact route.
- **Acknowledge within 5 working days**, even if the triage takes longer. Researchers will go public if they're ignored.
- Coordinate with the NCSC for anything significant.

## Secure by Design alignment

The Cabinet Office [Secure by Design](https://www.security.gov.uk/guidance/secure-by-design/) framework is mandatory for beta/live. Map the GDS Way practices above to its principles:

| Secure by Design principle | Covered above |
|---|---|
| Security risks understood throughout | Threat modelling, risk register |
| Use of secure infrastructure and platforms | Hosting skill: WAF, Front Door, Key Vault |
| Software supply chain security | Source-control skill: Dependabot, OIDC, SBOM |
| Identity and access well-managed | Least privilege, PIM, Conditional Access |
| Vulnerabilities effectively managed | Pen testing, vuln disclosure, secret scanning |

## Things to push back on

- "We'll use a service principal secret in GitHub for now." → OIDC, today.
- "Store the API key in App Service configuration." → Key Vault reference.
- "We're internal-only, we don't need a security.txt." → Public services need one; "internal" usually means "reachable from the internet with the right URL."
- "We'll do the threat model after MVP." → Threat model **is** part of MVP design. Retrofit is painful and expensive.
- "Pen test costs too much." → It's mandatory for beta/live. Budget it.

## When to defer to another skill

- The hosting / network topology being secured → `gds-way-azure-hosting`
- The pipeline doing the OIDC dance → `gds-way-github-source-control`
- Operational incident response (security incidents *are* incidents) → `gds-way-azure-operations`
- Logging access patterns for audit → `gds-way-azure-observability`
