# GitHub Repository Governance

How this repository is managed on GitHub: automation workflows, issue lifecycle, pull request rules,
releases, and dependency management. This file is the human-and-agent-readable map of `.github/`;
the YAML files are the enforcement.

> This document is filled from the workflows actually present in `.github/workflows/` of this repository.

---

## 1. Automation Workflows

| Workflow | Trigger | What it does |
|---|---|---|
| **CI** (`ci.yml`) | PR, push on `main`, manual | Sets up Flutter (stable), runs the full quality gate (`pre-commit`, strict tools) and the tests with coverage (`run-tests.sh`). |
| **Pull request governance** (`governance.yml`) | PR opened/edited/synchronize/reopened/ready_for_review | Validates the PR title and every commit (Conventional Commits), protected paths, and PR size (>500 lines warning, >1000 blocked); maintains a summary comment. |
| **Dependency review** (`security.yml`) | PR | `dependency-review-action`: fails on high-severity advisories and on AGPL/GPL licenses; scans recent commits for secret patterns. |
| **Workflow hygiene** (`workflow-hygiene.yml`) | PR, push on `main`, weekly (Mon 03:17), manual | Runs `verify_workflows.py`: action pins, permissions, concurrency, timeouts. |
| **Module scope** (`check-module-scope.yml`) | PR on `main` | Project-specific: restricts changed files to the module matching the source branch (`module-1-data`, `module-2-formations`, `module-3-inscrits`, `module-4-metier-ui`); the project lead `Juste012` is exempt. |
| **Issue detection (ANTIBUG)** (`issue-detection.yml`) | Daily 04:23 UTC, manual (`full_audit`) | Scheduled audit that opens evidence-backed bug/performance/logic/design issues; incremental scope from the last `ANTIBUG-LAST-AUDIT-SHA` marker comment. Requires the `ANTIBUG_AGENT_API_KEY` secret (template backend: Google Jules). |
| **Issue triage** (`issue-triage.yml`) | Issue opened/reopened/edited, manual | Deterministic first pass: adds at most 4 labels (`needs-triage`, `bug`, `enhancement`, `documentation`, `question`, `security`, `priority-high`) from the text; a maintainer must validate priority, scope and security reports. |
| **Release** (`release.yml`) | Push on `main`, manual (`dry-run`/`publish`) | Semantic release in the `release` environment when `semantic-release` is configured in `package.json`; otherwise reports that it is not configured. |

---

## 2. Issue Lifecycle

### Formatting (mandatory)

Templates in `.github/ISSUE_TEMPLATE/`: **Bug Report** (`[BUG]`, labels `bug` + `needs-triage`),
**Feature Request** (`[FEATURE]`, `enhancement` + `needs-triage`), **Documentation** (`[DOCS]`,
`documentation` + `needs-triage`). Blank issues are disabled (`config.yml`); usage questions go to
Discussions and vulnerabilities to the private advisory channel (see [`SECURITY.md`](../SECURITY.md)),
never public issues.

### Triage flow

1. Issue created → template labels applied automatically.
2. `issue-triage.yml` adds keyword-based labels (bounded to 4) and posts a triage summary.
3. Maintainers refine priority and scope; security reports go through the private advisory channel.

### Agent-created issues

Only evidence-backed issues from the scheduled ANTIBUG audit (`issue-detection.yml`) are opened by an
agent; no other agent-created issues are allowed.

---

## 3. Pull Request Rules

- **Delivery mode**: all non-trivial changes ship by PR only — see `AGENTS.md` §4 (Strict Review).
- **Title & commits**: Conventional Commits, enforced by `governance.yml`.
- **Size budget**: ≤ 500 changed lines recommended, 1000 hard limit (enforced by `governance.yml`).
- **Template**: `.github/PULL_REQUEST_TEMPLATE.md`.
- **Required reviews**: independent AI review bots + CI checks; 100% full-text comments read, 100% threads resolved.
- **Merge authority**: human maintainers only. Agents never merge.
- **Protected paths**: `AGENTS.md`, `CLAUDE.md`, `.gouvernance/**`, `.github/workflows/**`, `.github/scripts/**`, `.githooks/**`, `.GCC/PROTOCOL.md`, `CODEOWNERS`.

---

## 4. Releases

`release.yml` runs [semantic-release](https://semantic-release.gitbook.io/) only when it is configured
(the workflow checks `package.json` + `package-lock.json` + the `semantic-release` dependency). Manual
dispatches default to the safe `dry-run` mode; `publish` runs in the protected `release` environment.
Agents must never create tags or run publish steps manually.

---

## 5. Dependency Management

`dependabot.yml` checks weekly (max 5 open PRs per ecosystem): `github-actions`, `npm`, `pip`, `maven`,
`gomod`, `cargo`, `nuget`, `composer`. Note: the `pub` (Dart/Flutter) ecosystem is not listed yet.
On every PR, `security.yml` reviews dependency changes (fails on high severity; denies AGPL-1.0,
AGPL-3.0, GPL-2.0, GPL-3.0) and scans recent commits for leaked secrets.

---

## 6. Related Governance Files

| Topic | File |
|---|---|
| Accompanied agent rights matrix (active default) | [`accompanied-agent.md`](./accompanied-agent.md) |
| Autonomous agent policy (isolated runners only) | [`autonomous-agent.md`](./autonomous-agent.md) |
| AI code review policy | [`review-policy.md`](./review-policy.md) |
| Testing rules | [`testing-governance.md`](./testing-governance.md) |
| Vulnerability reporting | [`../SECURITY.md`](../SECURITY.md) |
| PR template | [`../.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) |
| Issue templates | [`../.github/ISSUE_TEMPLATE/`](../.github/ISSUE_TEMPLATE/) |
