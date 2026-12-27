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

Epic → Feature → Story → Task, joined with sub-issues. Story is optional: small work goes Feature → Task.

| Type | Use | Parent |
|---|---|---|
| Epic | A big goal, weeks to months | None |
| Feature | Something a user can use | Epic |
| Story | One user need, a few days: "As a ..., I want ..., so that ..." | Feature |
| Task | One piece of work | Story or Feature |
| Bug | Something that behaves wrongly | Feature, or none |

- **Product:** the built-in Repository field. No Team field.
- **Milestone:** a release the work aims at, per repository. It is not a level.
- **Labels:** `needs-triage`, and `P0`, `P1`, `P2`, matching Priority.

## Views

One project, two table views and a chart. Both tables are grouped by Repository and sorted by Priority.

| View | Where | Shows |
|---|---|---|
| Open | Tab | `is:issue is:open`: work to do or in progress |
| All | Tab | `is:issue`: everything, closed included |
| Progress | **Insights** button, Burn up chart | Open and completed over time |

Table columns:

| Column | Source |
|---|---|
| Title | The issue |
| Type | Built-in issue type: Epic, Feature, Story, Task, Bug |
| Status | Project field: To Do, In Progress, Done, Blocked |
| Priority | Organisation issue field: P0, P1, P2 |
| Sub-issues progress | Built in |

For one product, add `repo:krafterlabs/<name>` to the filter.

## Public and private tickets

Everything in this repository is public. Never file private work here.

- Private work is filed as an issue in the private repository of that code. A form adds it to the board if you can write to the board.
- The forms do not apply to the API or CLI: run `gh issue create --project "Krafter Labs"`.
- Public issues filed in `community` are added automatically.
- Keep the board private. On a public board, people without repository access cannot see private issues, but they can see draft items and the board itself.
- Keep a private epic and its tickets in private repositories.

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

1. **Organisation → Projects → New project → Table.** Name it `Krafter Labs` and keep it private.
2. Set the **Status** options to To Do, In Progress, Done, Blocked.
3. In the table, **+ → Add field → Priority**.
4. Create the two table views above and delete any others.

Then in the project's **Workflows**:

| Workflow | Setting |
|---|---|
| Auto-add to project | `community`, filter `is:issue`. Free allows one. The issue forms add their issues from any repository to the board, for people who can write to it. Use **Add item** for the rest |
| Item added to project | Status: To Do |
| Item closed, Pull request merged | Status: Done |
| Auto-archive items | `is:closed updated:<@today-4w` |
| Auto-add sub-issues to project | Turn on |
