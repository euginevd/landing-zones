# team-repo

Creates the team's private workload repo from `templates/team-repo/` (only in the tenant folder that owns it), gives the team write access, protects main with a ruleset, and adds a GitHub environment with the Actions variables the pipeline needs (deploy and plan role ARNs, region, state bucket). Prod needs a reviewer.
