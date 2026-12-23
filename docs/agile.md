# How we work

One board, the [Krafter Labs project](https://github.com/orgs/krafterlabs/projects), over the issues in this repository. Everything here is public.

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
  V -->|merged and released| D[Done]
```

## Board

| Column | Meaning |
|---|---|
| Backlog | Filed, not yet ready |
| Ready | Meets the definition of ready |
| In progress | Someone is working on it |
| In review | Waiting for review or release |
| Done | Meets the definition of done |

| Field | Values |
|---|---|
| Priority | P0 urgent, P1 this cycle, P2 soon, P3 someday |
| Work type | Bug, Feature, Work item, Epic |
| Product | Freehold, ACP, Organisation |
| Size | XS (hours), S (1 day), M (3 days), L (1 week), XL (split it) |
| Start date, Target date | Used by the roadmap |

Views: **Board**, **Table**, **Roadmap**.

## Issues

Every issue says **What, Why, Impact, How**. Work items and epics also have **Release notes**. Use the [issue forms](https://github.com/krafterlabs/community/issues/new/choose). Tools that file issues without a form use these headings:

```markdown
### What
### Why
### Impact
### How
Approach and acceptance criteria.
### Release notes
One user-facing line, or "None".
```

An epic groups work items as sub-issues.

## Definition of ready

- What, Why, Impact and How are filled in, with testable acceptance criteria.
- Priority, Work type, Product and Size are set. Size is L or smaller.
- Nothing blocks it.

## Definition of done

- Acceptance criteria are met.
- The change is reviewed and merged, with tests and docs where needed.
- Release notes are written, or marked "None".
- The issue is closed.

## Triage

Weekly, and sooner for P0. For each `needs-triage` issue:

1. Close duplicates and out-of-scope requests, with a reason.
2. Ask for missing information.
3. Set Priority, Work type, Product and Size, and add the `product:*` label.
4. Remove `needs-triage`. Move to Ready if it meets the definition of ready.

## Weekly cycle

1. **Start:** triage, then pick from the top of Ready by priority.
2. **During:** update the column as work moves. Label `blocked` and comment why.
3. **End:** close what is done, publish release notes, carry over the rest.

## WIP limits

| Column | Limit |
|---|---|
| In progress | 2 per person |
| In review | 3 in total |

Finish or review before starting something new.

## Labels

| Label | Use |
|---|---|
| `bug`, `enhancement`, `work-item`, `epic` | Kind of issue, set by the form |
| `needs-triage` | Not yet reviewed, set by the form |
| `blocked` | Waiting on something |
| `product:freehold`, `product:acp`, `product:organisation` | Product, set at triage |

## Pull requests

Describe What, Why, Impact and Release notes, and link the issue as `krafterlabs/community#N`. A link from another repository does not move the card by itself unless it uses a closing keyword such as `Closes`.

## Setup

For an organisation owner, once:

```sh
gh auth refresh -s project,repo
./scripts/setup-project.sh
```

The script creates the project (public), fields, Status options, views, repository link, labels and the `PROJECT_URL` variable. It can be run again.

Then by hand:

1. Create a token with organisation **Projects: read and write** and, on `community`, **Issues: read-only** (fine-grained), then run `gh secret set PROJECT_TOKEN --repo krafterlabs/community`.

And in the project UI, which the script does not configure:

2. **Workflows:** set "Item added to project" to Backlog, and check that "Item closed" and "Pull request merged" set Done.
3. **Roadmap view:** set the date fields to Start date and Target date.
4. **Board view:** set the column limit on In review. The per-person limit is a team rule.
5. Delete the empty default view, and add issues that already exist with **Add item**.
