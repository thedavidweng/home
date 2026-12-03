# Triage Labels

Canonical mapping between agent workflow triage roles and GitHub issue labels.

| Triage Role | GitHub Label | Meaning |
| --- | --- | --- |
| `needs-triage` | `needs-triage` | Maintainer needs to evaluate this issue |
| `needs-info` | `needs-info` | Waiting on reporter for more information |
| `ready-for-agent` | `ready-for-agent` | Fully specified, ready for an autonomous agent |
| `ready-for-human` | `ready-for-human` | Requires human implementation or decision |
| `wontfix` | `wontfix` | Will not be actioned |

Create missing labels in a new repository with:

```sh
gh label create needs-triage --color fbca04 --description "Maintainer needs to evaluate this issue"
gh label create needs-info --color c5def5 --description "Waiting on reporter for more information"
gh label create ready-for-agent --color 0e8a16 --description "Fully specified, ready for an autonomous agent"
gh label create ready-for-human --color 1d76db --description "Requires human implementation or decision"
gh label create wontfix --color ffffff --description "Will not be actioned"
```
