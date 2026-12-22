# Group ALZ library

A local library for the `alz` provider, layered on the Azure Landing Zones Library `platform/alz` at `2026.12.1` and `platform/amba` at `2026.10.0`.

| File | Use |
| --- | --- |
| `reef-hierarchy`, `reef-canary-hierarchy` architectures | Management groups only, created by `10-org` |
| `reef`, `reef-canary` architectures | Same groups with `exists: true` and the ALZ archetypes, assigned by `40-security` |
| `reef-amba` architecture | Azure Monitor Baseline Alerts on the existing platform and landing zone groups, assigned by `40-security` |
| `hierarchy_only` archetype | Empty, so `10-org` creates groups without policy |
| `root_reef` archetype override | ALZ `root` with `Deploy-MDFC-Config-H224` swapped for `Deploy-MDFC-Reef`, the same Defender set without CSPM, so no policy identity needs Owner (decision azure/0020). Re-copy both files from the library when bumping its `ref` |
| `transitional` archetype | Empty at the library level; `60-transitional` assigns the landing zone policies in DoNotEnforce |

Bump the `ref` in `alz_library_metadata.json` with the module version, and run `scripts/azure/check-alz-lib.py`.
