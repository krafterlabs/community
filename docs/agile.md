# How we work

GitHub Issues and two organisation projects: the public "Krafter Labs Roadmap" and "Krafter Labs Private". Free plan.

## Why GitHub Projects

| Tool (free plan) | Limit that matters | Verdict |
|---|---|---|
| GitHub Issues and Projects | 1 auto-add workflow per project; 50,000 items per project | **Chosen**: where the code is, nothing to sync |
| Linear | 2 teams, 250 issues | Too small for 10+ products |
| Plane Cloud | 12 seats | Second tracker to keep in sync |
| Zenhub | Repository and issue caps reported | Second layer over GitHub |

Checked December 2026. GitHub figures come from [GitHub's docs](https://docs.github.com/en/issues); the others from search results, so check the vendor's pricing page before relying on them.

## Grouping

Epic → Feature → Story → Task, joined with sub-issues. Story is optional: small work goes Feature → Task.

| Type | Use | Parent |
|---|---|---|
| Epic | A big goal, weeks to months | None |
| Feature | Something a user can use | Epic |
| Story | One user need, a few days: "As a ..., I want ..., so that ..." | Feature |
| Task | One piece of work | Story or Feature |
| Bug | Something that behaves wrongly | Feature, or none |

- **Product:** the Product field: Freehold, ACP, Touchstone or Organisation. No Team field.
- **Milestone:** a release the work aims at, per repository. It is not a level.
- **Labels:** `needs-triage`, and `P0`, `P1`, `P2`, matching Priority.

## Names

| What | Rule | Example |
|---|---|---|
| Board | `Krafter Labs Roadmap` (public, `community` only) and `Krafter Labs Private` (private repositories). No others. | |
| View | What it shows, ending in "work" | Open work, All work |
| Epic | The outcome, as a short phrase | One-step install |
| Feature | What a user can do, starting with a verb | Auto-pass low-risk pull requests |
| Story | The need in a few words; the "As a ..." sentence goes in the body | Waive a blocked rule |
| Task | A verb and an object | Test the Windows installer |
| Bug | What goes wrong | Search misses notes with accents |

Titles are in sentence case, with no `[Type]:` or `feat:` prefix, no product name unless the title is unclear without it, and no full stop. The type and product have their own fields. Commits and pull requests keep Conventional Commits.

## Views

The roadmap has two table views and a chart. Both tables are grouped by Product and sorted by Priority.

| View | Where | Shows |
|---|---|---|
| Open work | Tab | `is:issue is:open`: work to do or in progress |
| All work | Tab | `is:issue`: everything, closed included |
| Progress | **Insights** button, Burn up chart | Open and completed over time |

Table columns:

| Column | Source |
|---|---|
| Title | The issue |
| Type | Built-in issue type: Epic, Feature, Story, Task, Bug |
| Status | Project field: To Do, In Progress, Done, Blocked |
| Priority | Organisation issue field: P0, P1, P2 |
| Sub-issues progress | Built in |

For one product, add `product:<name>` to the filter.

## Public and private tickets

Every issue, task and feature is filed here, and everything here is public.

- Two exceptions stay private, in the repository they change: infrastructure work, and security problems.
- The roadmap is public and holds only `community` issues. Keep no draft items on it: everyone sees them.
- Private issues go on `Krafter Labs Private`.
- Auto-add puts `community` issues on the roadmap. Private issues are not covered by the forms; add them to the private board.
- The forms do not apply to the API or CLI: run `gh issue create --project "Krafter Labs Roadmap"`.
- Each issue names its product. The board groups by the Product field.

## Access

Create the `developers` team (**Organisation → Teams**), add the people, then give it **Write** on the board (**Project settings → Manage access**).

## Lifecycle

To Do → In Progress → Done. Move to Blocked while waiting on something.

A pull request that says `Closes #N` (or `Closes owner/repo#N`) is linked to the card; merging it closes the issue.

## Triage

Weekly, and sooner for P0. Filter `label:needs-triage`, then for each issue:

1. Close duplicates and out-of-scope requests, with a reason.
2. Ask for missing information.
3. Set the type and Priority.
4. Remove `needs-triage`.

## Definition of ready

- What, Why, Impact and How are filled in, with testable acceptance criteria.
- Type and Priority are set.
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

1. **Organisation → Projects → New project → Table.** Create `Krafter Labs Roadmap` (public) and `Krafter Labs Private` (private).
2. Set the **Status** options to To Do, In Progress, Done, Blocked.
3. In the table, **+ → Add field → Priority**.
4. Create the two table views above and delete any others.

Then in the project's **Workflows**:

| Workflow | Setting |
|---|---|
| Auto-add to project | `community`, filter `is:issue`. Free allows one. Set it on each project. Use **Add item** for the rest |
| Item added to project | Status: To Do |
| Item closed, Pull request merged | Status: Done |
| Auto-archive items | `is:closed updated:<@today-4w` |
| Auto-add sub-issues to project | Turn on |
