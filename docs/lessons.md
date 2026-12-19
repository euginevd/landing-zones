# Lessons learned

Things that went wrong or surprised us, so the next person or agent doesn't repeat them. Newest first.

## 2026-12-19: bootstrap build

- The registry at registry.terraform.io may be unreachable from locked-down build sandboxes. Providers can be mirrored from releases.hashicorp.com into a filesystem mirror, and vendor modules sourced from Git with a pinned tag instead of the registry.
