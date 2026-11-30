# 00 — Prerequisites

Audience: Implementer
Estimated time: ~60 minutes
Prerequisites: None
Related: [Setup index](README.md) · [docs/architecture.md](../../architecture.md) · [versions.yaml](../../../versions.yaml) · [ADR-0011](../../adr/0011-aks-node-vm-sku.md)

> The reference cluster was torn down after Topic 13. This topic only checks your machine and accounts — no AKS or other billable Azure resources. Index: [setup README](README.md).

---

## Topic goal

Prepare your workstation and Azure access so you can start Topic 01 without surprises. When you finish, you will have supported CLI versions, the correct subscription selected, D2s_v6/D4s_v6 availability confirmed in `germanywestcentral`, GitHub configured as `origin`, and passing pre-commit checks.

## Why this topic is required

Every later setup step builds on these tools and accounts. Skipping validation here often leads to confusing failures in Terraform, AKS, or GitOps topics that are easier to prevent than to debug.

## Before you begin

Run this guide once before [01-terraform-bootstrap.md](01-terraform-bootstrap.md), then repeat the validation section when you set up a new laptop, change subscriptions, or return after a long break.

For day-2 cluster work, use [operations](../../operations.md) and [runbooks](../../runbooks/README.md) instead of this guide.

## Prerequisites

- macOS, Linux, or WSL2 on Windows
- Internet access for package installs and Azure CLI login
- An Azure subscription where you can create resource groups (Owner or Contributor)
- Rights to register Azure DNS and create AKS resources (validated in later topics)
- Git installed
- A GitHub account with permission to create repositories (or access to an existing org repo)
- This project directory on your machine (cloned from GitHub or copied locally — Step 4 connects Git either way)

Required knowledge: basic shell, Git, and cloud CLI usage. No prior AKS experience required.

GitHub is the only Git remote for Argo CD, ADO integrations, and promotion. Azure DevOps is for CI and OIDC only. Set `origin` in Step 4, then patch `<GITHUB_ORG>` and `<REPO_NAME>` in GitOps YAML during Topics 05–12.

## Architecture context

The platform is a single AKS cluster in `germanywestcentral` with a `Standard_D2s_v6` system pool and `Standard_D4s_v6` user pools. Pin versions from [versions.yaml](../../../versions.yaml). You run every CLI step from your workstation starting in Topic 01 — there is no pre-built cluster.

```mermaid
flowchart LR
    YOU[Your workstation] -->|az terraform kubectl| AZURE[Azure Subscription]
    YOU -->|git pre-commit| REPO[boutique-aks-devsecops]
    REPO -->|Topic 01+| TF[Terraform state]
    TF --> AZURE
```

---

## Step-by-step implementation

### Step 1: Install core CLI tools

Goal: Install Terraform, Azure CLI, kubectl, Helm, Git, Python 3, and pre-commit at or above the minimum versions in [versions.yaml](../../../versions.yaml).

Why: Later topics depend on these CLIs, and outdated versions frequently break providers or the Kubernetes API.

Where: Your local machine (not Azure Cloud Shell for day-to-day work).

#### macOS (Homebrew)

```bash
brew install terraform azure-cli kubectl helm git python@3.12 pre-commit
```

#### Linux (apt example — adjust for your distro)

```bash
sudo apt-get update
sudo apt-get install -y git python3 python3-pip curl
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
# Install Terraform from HashiCorp repo per https://developer.hashicorp.com/terraform/install
pip install pre-commit
```

#### Verify versions

```bash
terraform version
az version
kubectl version --client
helm version
git --version
python3 --version
pre-commit --version
```

Expected: each command prints a version. Minimums from [versions.yaml](../../../versions.yaml):

| Tool | Minimum |
|------|---------|
| Terraform | >= 1.6.0 |
| kubectl client | 1.34+ (within one minor of AKS — see `versions.yaml`) |
| Helm | 3.14+ |
| Python | 3.10+ |
| pre-commit | 3.0+ |

Validation:

- [ ] `terraform version` shows `>= 1.6`
- [ ] `kubectl version --client` shows 1.34 or higher (or within one minor of `versions.yaml`)
- [ ] All commands exit with code 0

---

### Step 2: Authenticate to Azure and select subscription

Goal: Sign in with Azure CLI and select the subscription for this project.

Why: All `az` and Terraform work uses one subscription. A wrong choice puts resources in the wrong tenant or bill.

Where: Local machine.

```bash
az login
az account list --output table
az account set --subscription "<AZURE_SUBSCRIPTION_ID>"
az account show --output table
```

Replace `<AZURE_SUBSCRIPTION_ID>` with your subscription GUID from `az account list`.

Expected: `az account show` displays the chosen subscription name and `IsDefault: True`.

Validation:

```bash
az account show --query "{name:name, id:id, tenantId:tenantId}" -o json
```

- [ ] Subscription ID matches the one you intend to bill
- [ ] You have Contributor or Owner on this subscription (Azure Portal → Subscriptions → Access control)

Common problems:

| Symptom | Fix |
|---------|-----|
| `az login` opens browser but fails | Clear cache: `az account clear` then retry |
| Subscription not listed | Sign in with the correct Entra tenant; ask an admin for access |
| `AuthorizationFailed` later | Confirm RBAC on the subscription or resource group |

---

### Step 3: Verify VM SKU availability in `germanywestcentral`

Goal: Confirm `Standard_D4s_v6` and `Standard_D2s_v6` are available in `germanywestcentral` for your subscription.

Why: Topic 03 fails if those SKUs are blocked. See [ADR-0011](../../adr/0011-aks-node-vm-sku.md).

Where: Local machine (Step 2 complete).

```bash
az vm list-skus --location germanywestcentral --size Standard_D4s_v6 --all -o table
az vm list-skus --location germanywestcentral --size Standard_D2s_v6 --all -o table
```

Expected: rows with the `Restrictions` column empty or showing `None`:

```text
ResourceType     Locations           Name             Zones    Restrictions
---------------  ------------------  ---------------  -------  --------------
virtualMachines  GermanyWestCentral  Standard_D4s_v6  1,2,3    None
```

Validation:

- [ ] Both D4s_v6 and D2s_v6 show no `NotAvailableForSubscription` restriction
- [ ] If restricted, do not proceed to Topic 03 without a fallback SKU documented in ADR-0011

Recovery: If other regions are blocked but `germanywestcentral` is fine, keep that region. Change region only after updating `versions.yaml` and ADR-0011.

---

### Step 4: Connect local project to GitHub

Goal: Connect the project to GitHub with `origin` and at least one commit on `main`.

Why: Pre-commit, PRs, and GitOps need a pushable remote. Without Git and `origin`, Step 5 and Topics 05–12 break.

Where: Local machine (repository root) and GitHub (browser or `gh` CLI).

Replace placeholders:

| Placeholder | Meaning | Example |
|-------------|---------|---------|
| `<GITHUB_ORG>` | Your GitHub user or organization | `biroltilki` |
| `<REPO_NAME>` | Repository name | `boutique-aks-devsecops` |
| `<GITHUB_REPO_URL>` | HTTPS clone URL | `https://github.com/biroltilki/boutique-aks-devsecops.git` |

#### Step 4.1: Choose your path

| Situation | Path |
|-----------|------|
| Empty folder — want a fresh clone | Path A — clone from GitHub |
| Project files already on disk (no `.git`) | Path B — init local, create GitHub repo, push |
| Already cloned with a working `origin` | Path C — verify only |

---

#### Path A — Clone from an existing GitHub repository

Use when the repo already exists on GitHub (yours or a fork).

```bash
cd ~/Documents/Cursor   # or your preferred parent directory
git clone https://github.com/<GITHUB_ORG>/<REPO_NAME>.git
cd <REPO_NAME>
git status
git remote -v
git branch --show-current
```

Expected: `origin` matches your GitHub repo; branch is `main` (or `git checkout main`).

---

#### Path B — Local project exists; create GitHub repo and connect

Use when you already have project files locally but no Git remote yet.

B.1 — Verify local directory

```bash
cd /path/to/boutique-aks-devsecops
ls README.md docs/guides/setup/00-prerequisites.md versions.yaml
git status
```

If `git status` prints `fatal: not a git repository`, initialize Git:

```bash
git init -b main
git status
```

B.2 — Create an empty GitHub repository (GUI)

1. Sign in to [GitHub](https://github.com)
2. Click + (top right) → New repository
3. Owner: `<GITHUB_ORG>`
4. Repository name: `<REPO_NAME>` (e.g. `boutique-aks-devsecops`)
5. Description (optional): Azure AKS DevSecOps production reference
6. Visibility: Private recommended (reduces exposure; still never put secrets in Git)
7. Do not initialize with README, `.gitignore`, or license — your local tree already has these
8. Click Create repository
9. Copy the HTTPS URL (e.g. `https://github.com/<GITHUB_ORG>/<REPO_NAME>.git`)

B.3 — Connect remote and push

```bash
cd /path/to/boutique-aks-devsecops

# Confirm secrets are not staged
git status
# terraform.tfvars must NOT appear — it is gitignored

git remote add origin https://github.com/<GITHUB_ORG>/<REPO_NAME>.git
# If origin already exists with wrong URL: git remote set-url origin <GITHUB_REPO_URL>

git add .
git status
# Review: no terraform.tfvars, no *.pem, no .env files

git commit -m "chore: initial commit — boutique-aks-devsecops"
git push -u origin main
```

Authentication: GitHub does not accept account passwords for HTTPS push. Use one of:

- GitHub CLI (recommended): `gh auth login`, then push
- PAT: create at GitHub → Settings → Developer settings → Fine-grained token (Contents: Read and write)
- SSH: `git remote set-url origin git@github.com:<GITHUB_ORG>/<REPO_NAME>.git` with an SSH key

B.4 — Optional: create the repo with GitHub CLI

If [`gh`](https://cli.github.com/) is installed and authenticated:

```bash
cd /path/to/boutique-aks-devsecops
gh auth login
gh repo create <REPO_NAME> --private --source=. --remote=origin --push
```

Skip B.2–B.3 if this succeeds.

---

#### Path C — Verify existing clone

```bash
cd /path/to/boutique-aks-devsecops
git status
git remote -v
git branch --show-current
git log -1 --oneline
```

Expected:

```text
origin  https://github.com/<GITHUB_ORG>/<REPO_NAME>.git (fetch)
origin  https://github.com/<GITHUB_ORG>/<REPO_NAME>.git (push)
main
```

---

#### Step 4 validation

```bash
git remote get-url origin
git status
git branch --show-current
```

- [ ] `git status` works (not `fatal: not a git repository`)
- [ ] `origin` points to your GitHub HTTPS or SSH URL
- [ ] Branch is `main`
- [ ] At least one commit exists locally (`git log -1`)
- [ ] `git push origin main` succeeds (Path B) or the repo is up to date (Path A/C)
- [ ] GitHub web UI shows repository files (README, `docs/guides/setup/`, `terraform/`)

Common problems:

| Symptom | Fix |
|---------|-----|
| `fatal: not a git repository` | Path B: run `git init -b main` |
| `remote origin already exists` | `git remote -v` — use `set-url` if wrong |
| `Support for password authentication was removed` | Use a PAT, `gh auth login`, or SSH |
| `terraform.tfvars` in `git status` | Do not commit — check `.gitignore`; `git reset HEAD terraform.tfvars` |
| Large file rejected on push | Check the large-file hook limit; remove binaries from the commit |
| Empty GitHub repo has a template README | Prefer Path B step 7 (empty repo); otherwise delete or merge the template README |

---

### Step 5: Install pre-commit hooks

Goal: Enable pre-commit hooks for gitleaks, Terraform fmt, and YAML lint.

Why: Catches secrets and format issues before review. Requires Step 4.

Where: Local machine, repository root.

```bash
cd /path/to/boutique-aks-devsecops
pre-commit install
pre-commit run --all-files
```

Expected: hooks run; `terraform_validate` should pass on existing modules. `gitleaks`, `trailing-whitespace`, and `yamllint` should pass on existing docs.

Validation:

- [ ] `pre-commit install` prints `pre-commit installed at .git/hooks/pre-commit`
- [ ] `pre-commit run --all-files` completes without unexpected failures

Common problems:

| Symptom | Fix |
|---------|-----|
| `pre-commit install` fails — not a git repo | Complete Step 4 first |
| `terraform validate` fails | Paste the error — you may need `terraform init` in `terraform/bootstrap` or `terraform/environments/dev` |
| `yamllint` errors | Fix the reported lines or run from the repo root |
| `gitleaks` false positive | Review the match; never commit real secrets to “test” the hook |

---

### Step 6: Install optional tools (recommended before Topics 08–09)

Goal: Install optional tools used in Topics 08–09.

Why: Optional for Topic 01; installing now avoids stopping mid-setup later.

Where: Local machine.

| Tool | Used in | Install hint |
|------|---------|--------------|
| cosign 2.2.4 | Topic 09 sign/verify | `brew install cosign` or [sigstore releases](https://github.com/sigstore/cosign/releases) |
| Trivy | Topic 09 scan | `brew install trivy` (pin to [versions.yaml](../../../versions.yaml)) |
| kustomize | Topic 10 overlays | `brew install kustomize` |
| Kyverno CLI | Topic 08 policy tests | `brew install kyverno` |

```bash
cosign version
trivy --version
kustomize version
kyverno version
```

Validation: optional at Topic 00 — note which tools you installed for later.

---

## Validation (end-to-end)

Run this checklist before [01-terraform-bootstrap.md](01-terraform-bootstrap.md):

```bash
terraform version
az account show --query name -o tsv
az vm list-skus --location germanywestcentral --size Standard_D4s_v6 --all -o table | head -5
git remote -v
git status
pre-commit run --all-files
```

- [ ] All core CLI tools meet minimum versions
- [ ] Correct Azure subscription selected
- [ ] VM SKUs available in `germanywestcentral`
- [ ] GitHub `origin` configured; `main` branch pushed
- [ ] Pre-commit hooks installed and passing
- [ ] You have read the [architecture](../../architecture.md) summary and the [implementation plan](../implementation-plan.md) phase overview

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `az: command not found` | CLI not installed or not on PATH | Reinstall Azure CLI; restart the shell |
| `kubectl` connects to the wrong cluster | Old kubeconfig context | Topic 03 sets the correct context; for now `kubectl config get-contexts` |
| SKU list empty | Wrong region name | Use `germanywestcentral` exactly (no spaces) |
| SKU `NotAvailableForSubscription` | Regional or subscription quota | Try ADR-0011 fallbacks; request a quota increase in Azure Portal |
| pre-commit fails on `terraform validate` | Provider plugins not initialized | Run `terraform init` in `terraform/bootstrap` or `terraform/environments/dev` (not under `modules/`); paste the error if it persists |
| `git push` rejected (403/401) | GitHub auth | `gh auth login`, or configure a PAT / SSH key |
| `origin` missing | Step 4 skipped | `git remote add origin <GITHUB_REPO_URL>` |
| `az login` tenant mismatch | Multiple Entra tenants | `az login --tenant <TENANT_ID>` |

---

## Common mistakes

- Using Azure Cloud Shell as your only environment works for quick checks, but keep Terraform and kubeconfig workflows on your primary machine.
- Skipping the SKU check means Topic 03 `terraform apply` fails late with allocation errors.
- Committing `terraform.tfvars` with secrets — use `*.tfvars.example` only; real values stay local or in CI / OIDC.
- Skipping the GitHub remote — pre-commit and GitOps topics fail without `.git` and a pushable `origin`.
- Initializing the GitHub repo with a README when local files already exist — causes unrelated histories on first push; create an empty repo (Path B).
- Wrong region — keep everything in `germanywestcentral` unless ADR-0011 is updated.

---

## Security considerations

- Never paste client secrets, cosign private keys, or `terraform.tfvars` contents into issues or chat.
- `az login` stores credentials locally — lock your workstation; use `az account clear` on shared machines.
- Pre-commit gitleaks scans for accidental secret commits — do not disable it without a reason.
- Prefer least privilege: Contributor on a dedicated resource group is enough once Topic 02 creates it; subscription Owner is only needed for early setup.

---

## Further reading

- [Azure CLI install](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Terraform install](https://developer.hashicorp.com/terraform/install)
- [pre-commit](https://pre-commit.com/)
- [GitHub: Creating a new repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository)
- [GitHub CLI (`gh`)](https://cli.github.com/)
- [ADR-0011: AKS node VM SKUs and region](../../adr/0011-aks-node-vm-sku.md)
- [Architecture](../../architecture.md)

---

## Next step

Once validation is complete, continue to [01-terraform-bootstrap.md](01-terraform-bootstrap.md) to provision remote Terraform state.

Complete Topic 00 validation before you start Topic 01.
