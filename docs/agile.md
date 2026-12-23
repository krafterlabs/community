# How we work

GitHub Issues and one organisation project, "Krafter Labs". Free plan.

## Why GitHub Projects

| Tool (free plan) | Limit that matters | Verdict |
|---|---|---|
| GitHub Issues and Projects | 1 auto-add workflow per project; 50,000 items per project | **Chosen**: where the code is, nothing to sync |
| Linear | 2 teams, 250 issues | Too small for 10+ products |
| Plane Cloud | 12 seats | Second tracker to keep in sync |
| Zenhub | Repository and issue caps reported | Second layer over GitHub |

Checked December 2026. GitHub figures come from [GitHub's docs](https://docs.github.com/en/issues); the others from search results, so check the vendor's pricing page before relying on them.

## Grouping

```mermaid
flowchart TD
  O[Organisation] --> B[Project board: Krafter Labs]
  B --> Tm[Team field: one value per product]
  Tm --> E[Epic: an issue with the epic label]
  E --> T[Sub-issues: Feature, Task, Bug]
```

| Level | GitHub feature |
|---|---|
| Team (the product) | **Team** field on the board: Freehold, ACP, Touchstone, Organisation |
| Repository | Built-in **Repository** field. ACP includes `homebrew-tap`; Organisation is every repository without its own team, and work in no repository |
| Epic | Issue labelled `epic`, with sub-issues |
| Ticket | Sub-issue, or a standalone issue |
| Release | Milestone, per repository, named like the release tag |

| Type | Use |
|---|---|
| Epic | A large goal split into features, tasks and bugs |
| Feature | Something new a user can see or do |
| Task | Work that has to happen: test, set up, decide, research |
| Bug | Something that behaves wrongly |

Labels: `epic` (there is no Epic issue type), `P0` and `P1` (to filter before the Priority field is filled), `needs-triage`.

### One board, many views

One board, with a saved view per team (`team:"Freehold"`). Give a team its own board only if it needs different fields or a different audience: auto-add workflows are limited, and copying a board does not copy them.

### Fields and views

| Field | Values |
|---|---|
| Status | To Do, In Progress, Done, Blocked |
| Priority | P0 urgent, P1 next, P2 soon, P3 someday |
| Team | Freehold, ACP, Touchstone, Organisation |
| Start date, End date | Used by the roadmap |

Views: **Board** (grouped by Status), **Table**, **Roadmap**, and one board per team.

## Public and private tickets

Everything in this repository is public. Never file private work here.

```mermaid
flowchart LR
  F[Issue filed from a form] -->|added by the form| B[(Private board)]
  C[Public report in community] -->|auto-add| B
  S[Issue filed by the API or CLI] -->|added by hand| B
```

- Private work is filed as an issue in the private repository of that code. A form adds it to the board if you can write to the board.
- The forms do not apply to the API or CLI: run `gh issue create --project "Krafter Labs"`.
- Nothing sets **Team** automatically: set it at triage.
- Keep the board private. On a public board, people without repository access cannot see private issues, but they can see draft items and the board itself.
- Keep a private epic and its tickets in private repositories.
- Add new team values in the board's settings, not in files here.

## Access

Create the `developers` team (**Organisation → Teams**), add the people, then give it **Write** on the board (**Project settings → Manage access**).

## Lifecycle

```mermaid
flowchart LR
  I[Issue filed] --> B[To Do]
  B -->|pick up| P[In Progress]
  P -->|PR merged| D[Done]
  P -->|waiting on something| X[Blocked]
  X --> P
```

A pull request that says `Closes #N` (or `Closes owner/repo#N`) is linked to the card; merging it closes the issue.

## Triage

Weekly, and sooner for P0. In the **Triage** view, for each issue:

1. Close duplicates and out-of-scope requests, with a reason.
2. Ask for missing information.
3. Set the type, Team and Priority.
4. Remove `needs-triage`.

## Definition of ready

- What, Why, Impact and How are filled in, with testable acceptance criteria.
- Type, Priority and Team are set.
- Nothing blocks it.

## Definition of done

- Acceptance criteria are met.
- The change is reviewed and merged, with tests and docs where needed.
- Release notes are written, or marked "None".
- The issue is closed.

## Weekly cycle

1. **Start:** triage, then pick from the top of To Do by priority.
2. **During:** move the card. Move it to Blocked and comment why.
3. **End:** close what is done, publish release notes, carry over the rest.

Limit work in progress: 2 per person.

## Issues and pull requests

The forms live only in [`krafterlabs/.github`](https://github.com/krafterlabs/.github/tree/master/.github/ISSUE_TEMPLATE). Never add templates to another repository.

Every issue says **What, Why, Impact, How**. Tasks and epics also have **Release notes**. Use the [issue forms](https://github.com/krafterlabs/community/issues/new/choose). Tools that file issues without a form use these headings:

```markdown
### What
### Why
### Impact
### How
Approach and acceptance criteria.
### Release notes
One user-facing line, or "None".
```

Pull requests describe What, Why, Impact and Release notes, and link the issue: `Closes krafterlabs/community#N`.

## Setup

Once, by an organisation owner, in the browser:

1. **Organisation → Projects → New project → Board.** Name it `Krafter Labs` and keep it private.
2. Set the **Status** options to To Do, In Progress, Done, Blocked.
3. Add the fields: **Priority** and **Team** (single select, values above), **Start date** and **End date** (date).
4. Add the views above.

Then in the project's **Workflows**:

| Workflow | Setting |
|---|---|
| Auto-add to project | `community`, filter `is:issue`. Free allows one. It skips issues that already exist: use **Add item** for those |
| Item added to project | Status: To Do |
| Item closed, Pull request merged | Status: Done |
| Auto-archive items | `is:closed updated:<@today-4w` |
| Auto-add sub-issues to project | Turn on |

Also set the Roadmap date fields to Start date and End date.
