# Modules

Small building blocks, one folder per module, grouped by cloud: `aws/`, `azure/`, `gcp/` and `shared/` (cloud-neutral helpers such as naming and tags). Modules say *what* gets built; the folders that call them say *where*.

Each module has `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `tests/*.tftest.hcl` that run with mocked providers, and a `README.md`. Modules declare provider requirements but never configure providers.

Every README has the same shape: the module path as its title, what it builds and why, any notes for callers, then generated Inputs and Outputs tables. Regenerate the tables with `terraform-docs -c .terraform-docs.yml <folder>` after changing variables or outputs.
