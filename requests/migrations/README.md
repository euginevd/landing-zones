# Migrations

One file per brownfield wave (`wave-NN.yaml`, schema `requests/schemas/migration.v1.json`). The adoption report refreshes each account's readiness; the platform team changes `status` to `moved` when it's ready, and the 60-transitional layer refuses the move if any check fails.
