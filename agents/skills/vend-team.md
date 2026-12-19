# Skill: vend a team

1. Check the request file against `requests/schemas/request.v1.json` with `scripts/vend.py validate <file>`.
2. Run the placement policy: `scripts/vend.py place <file>`. Record the recommendation and any override reason in the pull request.
3. Generate the tenant folders: `scripts/vend.py generate <file>`. Never hand-edit the output.
4. Run `scripts/check.sh tenants/<team>/<app>`.
