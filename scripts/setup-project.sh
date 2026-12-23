#!/usr/bin/env bash
# Creates and configures issue types and the "Krafter Labs" project. Safe to run again.
# Needs gh and jq, signed in as an organisation owner:
#   gh auth refresh -s admin:org,project,repo
set -euo pipefail

ORG=krafterlabs
REPO=community
TITLE="Krafter Labs"
STATUSES='["Backlog","Ready","In progress","In review","Done"]'

die() { echo "error: $*" >&2; exit 1; }
warn() { echo "warning: $*" >&2; }
for cmd in gh jq; do command -v "$cmd" >/dev/null || die "$cmd is not installed"; done
gh auth status >/dev/null || die "run: gh auth login"

# 1. Issue types (organisation-wide)
types_help="check them in Organisation settings, Planning, Issue types"
if types=$(gh api "orgs/$ORG/issue-types"); then
  issue_type() {
    local have
    have=$(jq -r --arg n "$1" '[.[] | select((.name | ascii_downcase) == ($n | ascii_downcase))][0] | if . == null then "missing" elif .is_enabled == false then "disabled" else "ok" end' <<<"$types")
    case $have in
      ok) ;;
      disabled) warn "issue type $1 is disabled; $types_help" ;;
      *)
        if gh api -X POST "orgs/$ORG/issue-types" -f name="$1" -f color="$2" \
          -f description="$3" -F is_enabled=true >/dev/null; then
          echo "created issue type $1"
        else
          warn "could not create issue type $1; $types_help"
        fi
        ;;
    esac
  }
  issue_type Bug red "The product behaves wrongly"
  issue_type Issue orange "A problem or question not yet known to be a bug"
  issue_type Feature blue "New or better behaviour for users"
  issue_type Task yellow "Planned piece of work"
  issue_type Epic purple "An outcome made of several tickets"
else
  warn "could not read issue types; $types_help"
fi

# 2. Project. New projects are private: they also hold private repositories' issues.
projects=$(gh project list --owner "$ORG" --limit 100 --format json)
number=$(jq -r --arg t "$TITLE" '[.projects[] | select(.title == $t)][0].number // empty' <<<"$projects")
if [[ -z $number ]]; then
  number=$(gh project create --owner "$ORG" --title "$TITLE" --format json | jq -r .number)
  echo "created project #$number"
else
  echo "project #$number exists"
fi
project=$(gh project view "$number" --owner "$ORG" --format json)
url=$(jq -r .url <<<"$project")
[[ $(jq -r .public <<<"$project") != true ]] ||
  warn "project is public; make it private in project settings before adding private work"

# 3. Fields
field_list() { gh project field-list "$number" --owner "$ORG" --limit 100 --format json; }
fields=$(field_list)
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
single_select Product "Freehold,ACP,Organisation"
single_select Size "XS,S,M,L,XL"
date_field "Start date"
date_field "Target date"

# 4. Status options. Existing option ids are kept so items do not lose their status.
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

# 5. Views, including one board per Product value
# shellcheck disable=SC2016
views=$(gh api graphql -f org="$ORG" -F number="$number" -f query='
  query($org: String!, $number: Int!) {
    organization(login: $org) { projectV2(number: $number) {
      views(first: 100) { nodes { name } } } } }' \
  --jq '.data.organization.projectV2.views.nodes[].name')
view() { # name layout filter
  grep -qxF -- "$1" <<<"$views" && return 0
  gh api -X POST "orgs/$ORG/projectsV2/$number/views" \
    -f name="$1" -f layout="$2" -f filter="$3" >/dev/null
  echo "created view $1"
}
view Triage table "is:issue is:open label:needs-triage"
view Board board "is:issue"
view Table table "is:issue"
view Roadmap roadmap "is:issue type:Epic"
fields=$(field_list)
products=$(jq -r '.fields[] | select(.name == "Product") | .options[].name' <<<"$fields")
while IFS= read -r product; do
  [[ -z $product ]] || view "$product" board "is:issue product:\"$product\""
done <<<"$products"

# 6. Link the repository
gh project link "$number" --owner "$ORG" --repo "$REPO" >/dev/null

# 7. Labels
label() { gh label create "$1" --repo "$ORG/$REPO" --color "$2" --description "$3" --force >/dev/null; }
label needs-triage fbca04 "Not yet reviewed"
label blocked b60205 "Waiting on something"

cat <<MSG

Done: $url
Finish by hand: the project's Workflows and team access (docs/agile.md, "Setup" and "Teams").
MSG
