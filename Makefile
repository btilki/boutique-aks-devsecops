# Makefile — validation helpers only.
# Does NOT install CLIs, apply Terraform, or deploy to the cluster.
# Setup authority: docs/guides/setup/ (topics 00–13).

.PHONY: help lint docs-check pre-commit pr-validate checkov

help:
	@echo "Targets:"
	@echo "  make lint         - terraform fmt -check (when .tf files exist) + doc spines"
	@echo "  make docs-check   - verify docs tree, setup 00–13, ADRs, runbooks, key repo files"
	@echo "  make pre-commit   - run all pre-commit hooks"
	@echo "  make checkov      - run Checkov on terraform/"
	@echo "  make pr-validate  - local PR gates (pre-commit + TF + Checkov + kyverno)"

lint:
	@echo "==> doc spines"
	@test -f README.md
	@test -f LICENSE
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/setup/README.md
	@echo "==> terraform fmt -check on *.tf only (skip local *.tfvars)"
	@n=$$(find terraform -name '*.tf' -not -path '*/.terraform/*' 2>/dev/null | wc -l | tr -d ' '); \
	if [ "$$n" -eq 0 ]; then \
		echo "No .tf files — skip fmt"; \
	else \
		find terraform -name '*.tf' -not -path '*/.terraform/*' -exec terraform fmt -check {} \; ; \
	fi
	@echo "lint: OK"

docs-check:
	@echo "==> root + pillars"
	@test -f README.md
	@test -f LICENSE
	@test -f versions.yaml
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@echo "==> guides"
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/setup/README.md
	@test -f docs/guides/setup/00-prerequisites.md
	@test -f docs/guides/setup/01-terraform-bootstrap.md
	@test -f docs/guides/setup/02-azure-foundation.md
	@test -f docs/guides/setup/03-cluster-resources.md
	@test -f docs/guides/setup/04-ado-oidc.md
	@test -f docs/guides/setup/05-gitops-bootstrap.md
	@test -f docs/guides/setup/06-ingress-tls.md
	@test -f docs/guides/setup/07-secrets-csi.md
	@test -f docs/guides/setup/08-admission-policies.md
	@test -f docs/guides/setup/09-ci-pipeline.md
	@test -f docs/guides/setup/10-boutique-dev.md
	@test -f docs/guides/setup/11-observability.md
	@test -f docs/guides/setup/12-promotion-stage-prod.md
	@test -f docs/guides/setup/13-teardown.md
	@test ! -e docs/guides/setup/14-pr-ci.md
	@test ! -e docs/setup
	@echo "==> ADRs"
	@test -f docs/adr/0001-azure-cloud-provider.md
	@test -f docs/adr/0002-single-cluster-multi-namespace.md
	@test -f docs/adr/0003-kyverno-admission.md
	@test -f docs/adr/0004-argocd-gitops.md
	@test -f docs/adr/0005-cosign-key-based-signing.md
	@test -f docs/adr/0006-kustomize-boutique.md
	@test -f docs/adr/0007-no-service-mesh.md
	@test -f docs/adr/0008-ado-prod-approval-gate.md
	@test -f docs/adr/0009-mirror-upstream-images.md
	@test -f docs/adr/0010-destroy-acr-on-teardown.md
	@test -f docs/adr/0011-aks-node-vm-sku.md
	@test -f docs/adr/0012-loki-in-cluster-logging.md
	@test -f docs/adr/0013-deferred-optional-controls.md
	@test -f docs/adr/0014-sbom-cosign-attestations.md
	@test -f docs/adr/0015-falco-runtime-detection.md
	@test -f docs/adr/0016-namespace-kv-hardening.md
	@test -f docs/adr/0017-optional-zap-dast.md
	@echo "==> runbooks (lean set)"
	@test -f docs/runbooks/README.md
	@test -f docs/runbooks/argo-sync.md
	@test -f docs/runbooks/ingress.md
	@test -f docs/runbooks/kyverno.md
	@test -f docs/runbooks/ado-oidc.md
	@test -f docs/runbooks/promotion-rollback.md
	@test -f docs/runbooks/teardown.md
	@echo "==> proof assets"
	@test -f assets/images/aks-devsecops-repository-map.jpg
	@test -f assets/images/setup/05-argocd-applications-healthy.png
	@test -f assets/images/setup/09-ado-pipeline-supply-chain-success.png
	@test -f assets/images/setup/10-dev-boutique-homepage.png
	@echo "==> terraform / gitops / pipelines / policies"
	@test -f terraform/environments/dev/main.tf
	@test -f terraform/environments/dev/backend.tf
	@test -f gitops/bootstrap/root-app.yaml
	@test -f gitops/bootstrap/platform-apps.yaml
	@test -f pipelines/azure-pipelines.yml
	@test -f pipelines/azure-pipelines-promote.yml
	@test -f policies/kyverno/cluster/00-registry-allowlist.yaml
	@test -f policies/kyverno/cluster/02-verify-image-signatures.yaml
	@echo "==> content anchors"
	@grep -q 'germanywestcentral' docs/architecture.md
	@grep -q 'docs/guides/setup' README.md
	@grep -qi 'unsigned or floating tags should not reach the cluster' README.md
	@echo "docs-check: OK"

pre-commit:
	pre-commit run --all-files

checkov:
	./tests/terraform/checkov.sh

pr-validate:
	./tests/ci/pr-validate.sh
