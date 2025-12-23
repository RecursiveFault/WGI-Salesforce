# WGI Salesforce Repo

This repository is the shared source-of-truth for Salesforce metadata. It exists to:
- Track metadata changes over time (including changes made directly in Production)
- Improve visibility into what changed, when, and why

---

## Repo Structure

This repo contains retrieved metadata from Salesforce, including (but not limited to):
- Apex: `classes`, `triggers`
- UI: `lwc`, `aura`, `components`, `flexipages`, `layouts`
- Automation: `flows`
- Data model/config: `objects`, `customMetadata`, `standardValueSets`
- Security (as included): `permissionsets`, `sharingRules`
- Content: `staticresources`, `email`, `labels`, `tabs`, `pages`

---

## Operating Model (Current)

### Master branch
`master` should represents a snapshot of Production metadata.

### Feature branches
All planned work should be done in a branch:
- `feature/<short-description>`
- `bugfix/<short-description>`

### Pull Requests (Required)
All merges into `master` happen through a Pull Request.
PRs should include:
- What changed (plain language)
- Why it changed (business/technical reason)
- Sandbox where the changes were made (good to know for flow reviews, etc.)
- Any risks

Send a link to the PR in Slack so that all of the Sertus team is aware of changes. 

---

## How We Handle Changes Made Directly in Production

When Production metadata changes outside of a planned PR:

1. Create a branch
2. Retrieve the latest metadata from Prod
3. Commit with a descriptive message (example: `Removed field X from Season Requirement trigger`)
4. Open a PR into `master`
5. Tag Sertus collaborators for review

---