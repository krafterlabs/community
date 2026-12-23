#!/usr/bin/env bash
# Creates and configures the "Krafter Labs" project. Safe to run again.
# Needs: gh and jq, and  gh auth refresh -s project,repo
set -euo pipefail

ORG=krafterlabs
REPO=community
TITLE="Krafter Labs"
STATUSES='["Backlog","Ready","In progress","In review","Done"]'

die() { echo "error: $*" >&2; exit 1; }
for cmd in gh jq; do command -v "$cmd" >/dev/null || die "$cmd is not installed"; done
gh auth status >/dev/null || die "run: gh auth login"

# 1. Project
projects=$(gh project list --owner "$ORG" --limit 100 --format json)
number=$(jq -r --arg t "$TITLE" '[.projects[] | select(.title == $t)][0].number // empty' <<<"$projects")
if [[ -z $number ]]; then
  number=$(gh project create --owner "$ORG" --title "$TITLE" --format json | jq -r .number)
  echo "created project #$number"
  gh project edit "$number" --owner "$ORG" --visibility PUBLIC >/dev/null ||
    echo "warning: could not make the project public; change it in project settings" >&2
else
  echo "project #$number exists"
fi
project=$(gh project view "$number" --owner "$ORG" --format json)
url=$(jq -r .url <<<"$project")
# An existing private project may hold private items, so never flip it here.
[[ $(jq -r .public <<<"$project") == true ]] ||
  echo "warning: project is private; check its items, then change visibility in settings" >&2

# 2. Fields
fields=$(gh project field-list "$number" --owner "$ORG" --limit 100 --format json)
has_field() { jq -e --arg n "$1" 'any(.fields[]; .name == $n)' <<<"$fields" >/dev/null; }
single_select() {
  has_field "$1" && return 0
  gh project field-create "$number" --owner "$ORG" --name "$1" \
    --data-type SINGLE_SELECT --single-select-options "$2" >/dev/null
  echo "created field $1"
}
date_field() {
  has_field "$1" && return 0
  gh project field-create "$number" --owner "$ORG" --name "$1" --data-type DATE >/dev/null
  echo "created field $1"
}
single_select Priority "P0,P1,P2,P3"
# "Type" is taken by GitHub's built-in issue types, hence "Work type".
single_select "Work type" "Bug,Feature,Work item,Epic"
single_select Product "Freehold,ACP,Organisation"
single_select Size "XS,S,M,L,XL"
date_field "Start date"
date_field "Target date"

# 3. Status options. Existing option ids are kept so items do not lose their status.
# shellcheck disable=SC2016
status=$(gh api graphql -f org="$ORG" -F number="$number" -f query='
  query($org: String!, $number: Int!) {
    organization(login: $org) { projectV2(number: $number) {
      field(name: "Status") { ... on ProjectV2SingleSelectField {
        id options { id name color description } } } } } }' \
  --jq .data.organization.projectV2.field)
options=$(jq -c --argjson want "$STATUSES" '
  .options as $have
  | def key: ascii_downcase | if . == "todo" then "backlog" else . end;
    ($want | map(. as $n
       | (([$have[] | select((.name | key) == ($n | key))][0]) // {color: "GRAY", description: ""})
       | .name = $n))
    + [$have[] | select((.name | key) as $k | $want | map(key) | index($k) | not)]' <<<"$status")
if [[ $(jq -c '[.options[].name]' <<<"$status") != "$(jq -c 'map(.name)' <<<"$options")" ]]; then
  # shellcheck disable=SC2016
  jq -n --arg id "$(jq -r .id <<<"$status")" --argjson options "$options" '{
    query: "mutation($input: UpdateProjectV2FieldInput!) { updateProjectV2Field(input: $input) { clientMutationId } }",
    variables: {input: {fieldId: $id, singleSelectOptions: $options}}}' |
    gh api graphql --input - >/dev/null
  echo "updated Status options"
fi

# 4. Views
# shellcheck disable=SC2016
views=$(gh api graphql -f org="$ORG" -F number="$number" -f query='
  query($org: String!, $number: Int!) {
    organization(login: $org) { projectV2(number: $number) {
      views(first: 50) { nodes { name } } } } }' \
  --jq '.data.organization.projectV2.views.nodes[].name')
for view in Board:board Table:table Roadmap:roadmap; do
  name=${view%:*}
  grep -qxF "$name" <<<"$views" && continue
  gh api -X POST "orgs/$ORG/projectsV2/$number/views" \
    -f name="$name" -f layout="${view#*:}" -f filter="is:issue" >/dev/null
  echo "created view $name"
done

# 5. Link the repository
gh project link "$number" --owner "$ORG" --repo "$REPO" >/dev/null

# 6. Labels
label() { gh label create "$1" --repo "$ORG/$REPO" --color "$2" --description "$3" --force >/dev/null; }
label bug d73a4a "Something is broken"
label enhancement a2eeef "Feature or improvement"
label work-item 1d76db "Planned piece of work"
label epic 5319e7 "Goal made of several work items"
label needs-triage fbca04 "Not yet reviewed"
label blocked b60205 "Waiting on something"
label product:freehold 0e8a16 "Freehold"
label product:acp 006b75 "ACP"
label product:organisation c5def5 "Organisation-wide"

# 7. Turn on the add-to-project workflow
gh variable set PROJECT_URL --repo "$ORG/$REPO" --body "$url" >/dev/null

cat <<EOF

Done: $url
Finish by hand (see docs/agile.md, "Setup"):
  1. Add the secret:  gh secret set PROJECT_TOKEN --repo $ORG/$REPO
  2. In the project UI, set workflows, the roadmap dates and WIP limits.
EOF
