---
name: gds-way-azure-observability
description: 'Apply GDS Way logging, monitoring and alerting standards on Azure. Covers storing and querying logs (Log Analytics workspace, KQL, structured JSON, retention/archive), monitoring with Application Insights and Azure Monitor metrics (USE and RED, OpenTelemetry for vendor-neutral instrumentation, W3C Trace Context for distributed tracing), managing alerts (Azure Monitor alert rules, action groups, PagerDuty/Opsgenie on-call rotations, every alert actionable, alert on user-perceptible symptoms not on CPU), defining Service Level Objectives with error budgets, and running SLI workshops (latency, availability, correctness, freshness — not vanity metrics). Use this skill for ANY question about logging, monitoring, alerting, dashboards, KQL, Application Insights, OpenTelemetry on Azure, SLOs, SLIs, error budgets, on-call practice, or "how do we know if our service is working?".'
---

# gds-way-azure-observability

GDS Way standards for logging, monitoring and alerting, applied to Azure. The GDS Way leans on Prometheus/Grafana/AWS CloudWatch in places; this skill maps the principles to Azure Monitor, Log Analytics and Application Insights.

## Authoritative sources

- https://gds-way.digital.cabinet-office.gov.uk/standards/logging.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/monitoring.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/alerting.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/slo.html
- https://gds-way.digital.cabinet-office.gov.uk/standards/slis.html
- https://learn.microsoft.com/azure/azure-monitor/
- https://learn.microsoft.com/azure/azure-monitor/app/app-insights-overview
- https://opentelemetry.io/docs/languages/ — vendor-neutral instrumentation
- https://sre.google/sre-book/service-level-objectives/ — Google SRE chapter on SLOs (the GDS Way's source)

Check `last_reviewed_on` on each GDS Way page before quoting.

## Logging

### What good looks like

- **Structured JSON logs.** One event per log line. Include `timestamp`, `level`, `service`, `traceId`, `spanId`, `userId` (pseudonymous), the event-specific fields.
- **No PII or secrets in logs.** Pen-test teams *will* find them. Filter at the SDK level, not in the log pipeline.
- **Correlate.** Every log line for a request carries the same `traceId`. Application Insights and OpenTelemetry handle this automatically when configured.

### On Azure

- **Log Analytics workspace** is the destination. One workspace per environment usually; consolidate at the management-group level for cross-workload queries with Cross-Workspace queries.
- **Diagnostic settings** on every resource → send to Log Analytics. Enforce via Azure Policy (`Deploy diagnostic settings to...` built-ins).
- **Retention**: 30 days interactive, 1–2 years in Archive tier for compliance. Cheaper than long interactive retention.
- **KQL** is the query language. Example: find all 5xx responses from your app in the last hour:

```kql
AppRequests
| where TimeGenerated > ago(1h)
| where ResultCode >= 500
| summarize count() by bin(TimeGenerated, 5m), OperationName
```

## Monitoring

### What to measure (USE and RED)

- **USE** for resources: Utilisation, Saturation, Errors.
- **RED** for requests: Rate, Errors, Duration.
- Track both. Resource metrics tell you *why*; request metrics tell you *whether users are affected*.

### On Azure

- **Application Insights** for application telemetry. Auto-instrumentation for .NET/Node/Python/Java; OpenTelemetry SDK for everything else (preferred long-term — vendor-neutral).
- **Azure Monitor Metrics** for platform telemetry (App Service CPU, Container Apps replicas, Front Door request count).
- **Workbooks** for dashboards that live alongside the service in code (deploy via Bicep/Terraform). Don't build dashboards in the portal that no-one knows how to recreate.
- **Distributed tracing**: instrument inbound, outbound, and the bits in between. W3C Trace Context (`traceparent` header) is the standard — Application Insights speaks it natively.

## Alerting

### Principles

- **Every alert must be actionable.** If it fires and the on-call's only option is to silence it, delete it.
- **Alert on symptoms, not causes.** "Users can't log in" beats "CPU is at 80%".
- **Page only for things that need a human now.** Everything else goes to a ticket queue.

### On Azure

- **Azure Monitor alert rules** triggered by metric, log query (KQL), or activity log.
- **Action groups** route alerts to email, SMS, webhook, or — preferred — **PagerDuty / Opsgenie** for proper on-call rotation, escalation, and acknowledgement tracking.
- Keep alert rules in Bicep/Terraform alongside the service. Document the runbook URL in the alert description.
- Run **alert reviews** monthly: which fired? Which were actioned? Which can be tuned or deleted?

## Service Level Objectives and Indicators

### SLI workshop

Run a workshop with engineers + product + support to pick **3–5 SLIs**. Not 30. Candidates:

- **Availability**: % of requests that returned a non-5xx in N minutes.
- **Latency**: 95th-percentile request duration under X ms.
- **Correctness**: % of background jobs that completed successfully.
- **Freshness**: % of data refreshes that landed within Y minutes of source.

Each SLI is measurable, has a clear numerator/denominator, and reflects a user-perceptible thing.

### SLOs and error budgets

For each SLI, pick a **target** (the SLO) that's achievable and meaningful: 99.5% availability, p95 < 800ms. **Error budget** = `1 – SLO`. If you've burned the budget for the month, slow releases and pay down reliability work; if you have budget to spare, ship more.

Publish SLO state on a public-internal page so product and engineering see the same numbers.

## Things to push back on

- "Let's just turn on all the logs at maximum verbosity." → You'll bury the signal and burn budget.
- "We don't need an SLO — we just want it to be fast." → "Fast" is not measurable; "p95 < 500ms" is.
- "Page on CPU > 70%." → Page on user impact, not on a proxy.
- "Build the dashboard in the portal." → It'll be lost. Bicep + Workbook JSON, in the repo.
- "We'll add tracing later." → Retrofit is much more painful than instrument-from-day-one.

## When to defer to another skill

- The deploy pipeline that ships the diagnostic settings → `gds-way-github-source-control`
- Incident response process when an alert fires → `gds-way-azure-operations`
- Auditing access to logs (who read which workspace) → `gds-way-azure-security`
- Where the workload actually runs → `gds-way-azure-hosting`
