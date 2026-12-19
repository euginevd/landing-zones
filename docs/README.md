---
type: index
owner: platform team
status: current
last-reviewed: 2026-12-19
---

# Docs

The docs follow [Diátaxis](https://diataxis.fr/): each page is one type, so you know what you'll get before you open it.

| Type | For | Where |
| --- | --- | --- |
| How-to | Getting a job done | [Taking it to production](guides/production.md), [runbooks](runbooks/README.md) |
| Reference | Looking something up | [Specs](spec/), [roadmap](roadmap.md), [standards](standards/README.md), [compatibility](compatibility.md), [information security policy](policies/information-security-policy.md) |
| Explanation | Understanding why | [Intent](intent.md), [architecture](architecture.md), [decision records](decisions/README.md), [lessons](lessons.md) |

## Conventions

- Front matter on every page: `type`, `owner`, `status` (draft, current, superseded) and `last-reviewed`. Standards add `next-review`, `policy` and `phase`; decision records use `date` and `supersedes`.
- One template per type: [runbook](runbooks/template.md), [standard](standards/template.md), [decision record](decisions/template.md). Module and blueprint READMEs end with generated Inputs and Outputs ([modules](../modules/README.md)).
- Short kebab-case file names, plain Australian English, one idea per page. Link to the page that owns a fact instead of repeating it.
- Code-side READMEs (modules, platform layers, policies, scripts) have no front matter: they describe the folder they sit in.
