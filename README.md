# Evidence Hound

<img src="docs/assets/brand/logo.svg" alt="Evidence Hound logo: a paw print over a shield with a tick" width="120" align="right">

[![CI](https://github.com/tnbozman/evidence-hound/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/tnbozman/evidence-hound/actions/workflows/ci.yml)
[![CodeQL](https://github.com/tnbozman/evidence-hound/actions/workflows/github-code-scanning/codeql/badge.svg)](https://github.com/tnbozman/evidence-hound/security/code-scanning)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/tnbozman/evidence-hound/badge)](https://scorecard.dev/viewer/?uri=github.com/tnbozman/evidence-hound)
[![Licence: Apache-2.0](https://img.shields.io/github/license/tnbozman/evidence-hound)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/tnbozman/evidence-hound)](https://github.com/tnbozman/evidence-hound/releases/latest)

*Sniffs out compliance evidence from your systems and fetches it into CISO Assistant, on schedule, every time.*

Small businesses in the defence industry must reach and then sustain cyber compliance, such as Essential Eight Maturity Level 2 (DISP, Australia) or NIST SP 800-171 (CMMC, US), usually without a dedicated CISO or GRC team.

This project shows how to do that with open-source tools:

- **Self-hosted [CISO Assistant](https://github.com/intuitem/ciso-assistant-community)** on Docker is the system of record.
- **Collectors** gather evidence and control status from your systems on a schedule and update CISO Assistant audits, giving continuous compliance instead of a once-a-year scramble.
- **A broad set of CISO Assistant features** (compliance assessments, applied controls, evidence, risks, third parties, policies, exceptions, findings, recurring tasks) keeps assurance current between audits.

It is designed to be built and run by an ordinary in-house IT and software team, with AI-assisted development doing most of the build and automation doing most of the upkeep.

> **Install and docs:** the [documentation site](https://tnbozman.github.io/evidence-hound/) starts with [getting started](docs/getting-started.md); each [release](https://github.com/tnbozman/evidence-hound/releases) lists the install commands.
>
> **`hound` cheat sheet:** every command and its options on one page, the typical paths on the next. [PDF](docs/cheatsheet.pdf) · [Markdown](docs/cheatsheet.md)

## What this repo provides

| Part | Purpose |
| --- | --- |
| Core library | One standard way to update a CISO Assistant audit: evidence, framework-neutral check results, applied control status. Maps to CISO Assistant's dispatcher messages (`upload_attachment`, `update_requirement_assessment`, `update_applied_control`). |
| Publisher | Sends updates to the CISO Assistant REST API. |
| Framework mappings | One file per framework turns neutral checks into requirement results. Essential Eight first, with an advisory crosswalk to NIST SP 800-171 ([mapping files](docs/mapping-files.md), [answering a prime's questionnaire](docs/adopt/answer-a-prime-questionnaire.md)). |
| Collector SDK | A plugin interface, template and test kit. A collector only talks to its target system. |
| Manual-upload collector | For systems without a usable API: schedule, upload, same audit updates. |
| Reference collectors | Microsoft 365 and vulnerability scan import as code; Sophos Central, Terraform pipelines and CISO Assistant itself as REST profiles; manual-upload templates for everything else, including backup restore tests. |
| AI governance | The Australian *Guidance for AI Adoption* (AI6) as a programme beside cyber compliance: an AI system register kept in your repo and shown in CISO Assistant, checked on every run. See the [primer](docs/ai-grc-primer.md) and [docs/ai-grc.md](docs/ai-grc.md). |
| Reporting | Monthly security committee report (operational) and quarterly board report (governance), generated from CISO Assistant data ([reporting](docs/reporting.md), [committee](docs/govern/security-committee.md), [board](docs/govern/board-reporting.md)). |
| Adoption and operation | [Moving registers out of spreadsheets](docs/adopt/migrate-from-spreadsheets.md), [guides per role](docs/operate/README.md), [training outlines](docs/training/README.md) and a [continuous compliance procedure](docs/govern/continuous-compliance-procedure.md). |
| Reference deployment | Docker Compose for CISO Assistant plus the collector runner, with backups and hardening notes. |

Your organisation's configuration (system names, tenant IDs, audit IDs, mappings with real observations) never goes in this repo. Keep it in a private deployment repo.

## How the work is organised

- Delivery is planned as sprints in [`docs/sprints/`](docs/sprints/README.md). Each sprint file lists tasks with acceptance criteria and the tests to write first.
- A sprint starts with the **Start sprint** workflow (Actions tab) or `scripts/start-sprint.sh sNN`, which creates `sprint/sNN-<slug>` and a draft PR.
- Every task is implemented by strict test-driven development (red, green, refactor). See [`docs/engineering.md`](docs/engineering.md).
- CI, CodeQL, secret scanning and Dependabot results are the feedback loop. See [`docs/closed-loop.md`](docs/closed-loop.md).
- Claude Code implements tasks one at a time following [`CLAUDE.md`](CLAUDE.md).

## Develop

You only need Docker and VS Code (or GitHub Codespaces). Open the repo and choose **Reopen in Container**. The dev container has the SDK, test tools, debugger, GitHub CLI, Claude Code and Docker for running a local CISO Assistant.

## Try it with a local CISO Assistant

The dev container starts one for you. It runs on the same Docker network as a disposable, seeded CISO Assistant (backend, frontend and Caddy; see [`.devcontainer/compose.yml`](.devcontainer/compose.yml)). On start it waits for the seed and writes `.dev/ca.env`; it applies no scope, so CISO Assistant holds only what you apply. To load the fictional example ([`examples/compliance-repo/scope/`](examples/compliance-repo/scope/)), run `scripts/ca-apply-scope.sh`. `hound` reaches the API as `http://backend:8000/api/`:

```console
$ set -a && . .dev/ca.env && set +a
$ make run ARGS="run --config examples/example-pty-ltd.yaml"
```

The UI is at <https://localhost:8443> on your machine. To seed again (a new token), run `docker compose -f .devcontainer/compose.yml run --rm ca-seed` on the host, then `scripts/dev-ca-env.sh` in the dev container (and `scripts/ca-apply-scope.sh` for the example). `docker compose -f .devcontainer/compose.yml down -v` on the host removes everything, including the data.

Outside the dev container, `make ca-up` starts a disposable CISO Assistant (pinned release, SQLite) and seeds it with a service-account token, then applies the fictional Example Pty Ltd scope: its libraries, perimeter, systems, audits, documents and applied controls. Open <https://localhost:8443> and sign in as `admin@example.com` (password `HOUND_CA_ADMIN_PASSWORD`, default `change-me-local-only`). Then follow [`docs/publishing.md`](docs/publishing.md) to publish the example run. `make ca-down ARGS=-v` removes it.

To try the whole product step by step, run `make trial` ([local trial](docs/tutorials/local-trial.md)): it sets up a new organisation with `hound init` and `hound add` ([guided setup](docs/guided-setup.md)), adds manual evidence and controls, then your own Sophos Central tenant.

## Licence

Apache-2.0. CISO Assistant itself is AGPL-3.0 and is used over its API only.
