# Rogue AWS accounts

**Use when:** finance, expense checks or a Wiz scan find an AWS account outside the organisation that's paid by the bank or holds its data.
**Who:** CloudOps with security engineering.

1. Identify the owner and what runs in it. Freeze new spend with the owner's agreement.
2. Invite it into the organisation; once accepted it lands in Transitional.
3. Add it to the next wave in `requests/migrations/` with status `invited`, then follow the brownfield path (docs/intent.md 1.9).
4. If the data or workload can't be justified, migrate what's needed, then close it through a Decommission request.
