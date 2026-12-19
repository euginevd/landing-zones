# Modules

Small building blocks, one folder per module, grouped by cloud: `aws/`, `azure/`, `gcp/` and `shared/` (cloud-neutral helpers such as naming and tags). Modules say *what* gets built; the folders that call them say *where*.

Each module has `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, a `README.md` and `tests/*.tftest.hcl` that run with mocked providers. Modules declare provider requirements but never configure providers.
