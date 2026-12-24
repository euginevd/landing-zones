# Docs

The docs follow [Diátaxis](https://diataxis.fr/): each page is one type, so you know what you'll get before you open it.

| Type | For | Where |
| --- | --- | --- |
| How-to | Getting a job done | [Walkthrough](guides/walkthrough.md), [taking it to production](guides/production.md), [connecting ServiceNow](guides/servicenow.md), [runbooks](runbooks/README.md) |
| Reference | Looking something up | [Requirements](requirements.md), [specs](spec/), [roadmap](roadmap.md), [standards](standards/README.md), [compatibility](compatibility.md), [information security policy](https://github.com/euginevd/reef-architecture/blob/main/policies/pol-001-information-security.md) in reef-architecture |
| Explanation | Understanding why | [Context](context.md), [intent](intent.md), [architecture](architecture.md), [decision records](decisions/README.md), [lessons](lessons.md) |

## Conventions

- No front matter: GitHub shows it as a table at the top of the page. Owners come from CODEOWNERS and the index tables (standards, decisions), and review history from git.
- One template per type: [runbook](runbooks/template.md), [standard](standards/template.md), [decision record](decisions/template.md). Module and blueprint READMEs end with generated Inputs and Outputs ([modules](../modules/README.md)).
- Short kebab-case file names, plain Australian English, one idea per page. Link to the page that owns a fact instead of repeating it.
- The root README follows the outline shared with aml-agents: title and pitch, the problem, a working example, Start here, architecture, security, how it works, operating model, run it locally, status and evidence, diagram library, repository map, companion project. Long reference tables sit in collapsible sections. Test counts are written by `scripts/readme-counts.py` and checked by the policy tests, never typed by hand.
