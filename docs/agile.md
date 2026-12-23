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
  B --> P[Product field: one value per product]
  P --> E[Epic: an issue of type Epic]
  E --> T[Sub-issues: Feature, Task, Bug, Issue]
  O --> Tm[Team: one per product]
  Tm -.owns.-> P
```

| Level | GitHub feature |
|---|---|
| Product | **Product** field on the board (up to 50 values) |
| Epic | Issue of type Epic with sub-issues (100 per parent, 8 levels) |
| Ticket | Sub-issue, or a standalone issue |
| Release | Milestone, per repository, named like the release tag |
| Team | Organisation team per product |

| Type | Use |
|---|---|
| Bug | The product behaves wrongly |
| Issue | A problem or question not yet known to be a bug |
| Feature | New or better behaviour for users |
| Task | Planned work: chores, docs, operations |
| Epic | An outcome made of several tickets |

Labels are only for states that have no field: `needs-triage` and `blocked`.

### One board, many views

One board, with a saved view per product (`product:"Freehold"`). Give a product its own board only if it needs different fields or a different audience: auto-add workflows are limited, and copying a board does not copy them.

### Fields and views

| Field | Values |
|---|---|
| Status | Backlog, Ready, In progress, In review, Done |
| Priority | P0 urgent, P1 this cycle, P2 soon, P3 someday |
| Product | One per product |
| Size | XS (hours), S (1 day), M (3 days), L (1 week), XL (split it) |
| Start date, Target date | Used by the roadmap |

Views: **Triage**, **Board**, **Table**, **Roadmap** (epics), and one board per product.

## Public and private tickets

Everything in this repository is public. Never file private work here.

```mermaid
flowchart LR
  C[Public issue in community] -->|auto-add| B[(Private board)]
  R[Issue in a private repository] -->|added when filed| B
```

- Private work is filed as an issue in the private repository of that code, then added to the same board (free). Pick the board under **Projects** on the issue, or run `gh issue create --project "Krafter Labs"`.
- Keep the board private. On a public board, people without repository access cannot see private issues, but they can see draft items and the board itself.
- Keep a private epic and its tickets in private repositories.
- Add new product values in the board's settings, not in files here.

## Teams

Create one team per product (**Organisation → Teams**), add the people, then give the team **Write** on the board (**Project settings → Manage access**) and on its repositories.

## Lifecycle

```mermaid
flowchart LR
  I[Issue filed] --> B[Backlog]
  B -->|triage| Q{Accept?}
  Q -->|no| X[Closed: not planned]
  Q -->|yes| R[Ready]
  R -->|pick up| P[In progress]
  P -->|PR open| V[In review]
  V -->|changes| P
  V -->|merged| D[Done]
```

## Triage

Weekly, and sooner for P0. In the **Triage** view, for each issue:

1. Close duplicates and out-of-scope requests, with a reason.
2. Ask for missing information.
3. Set the type, Product, Priority and Size.
4. Remove `needs-triage`. Move to Ready if it meets the definition of ready.

## Definition of ready

- What, Why, Impact and How are filled in, with testable acceptance criteria.
- Type, Priority, Product and Size are set. Size is L or smaller.
- Nothing blocks it.

## Definition of done

- Acceptance criteria are met.
- The change is reviewed and merged, with tests and docs where needed.
- Release notes are written, or marked "None".
- The issue is closed.

## Weekly cycle

1. **Start:** triage, then pick from the top of Ready by priority.
2. **During:** move the card. Label `blocked` and comment why.
3. **End:** close what is done, publish release notes, carry over the rest.

Limit work in progress: 2 per person in In progress, 3 in total in In review.

## Issues and pull requests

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

For an organisation owner, once, with your own `gh` sign-in:

```sh
gh auth refresh -s admin:org,project,repo
./scripts/setup-project.sh
```

The script creates the issue types, the private project, fields, Status options, views, repository link and labels. Run it again after adding a product, to get that product's view.

Then in the project's **Workflows**, which the script does not configure:

| Workflow | Setting |
|---|---|
| Auto-add to project | `community`, filter `is:issue`. Free allows one. It skips issues that already exist: use **Add item** for those |
| Item added to project | Status: Backlog |
| Item closed, Pull request merged | Status: Done |
| Auto-archive items | `is:closed updated:<@today-4w` |
| Auto-add sub-issues to project | Turn on, if listed |

Also set the Roadmap date fields to Start date and Target date.
