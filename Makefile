MODULES := . clients/connectrpc_client clients/grpc_client launcher/ops/sentry \
	transport/connectrpc_transport transport/grpc_transport

.PHONY: fmt lint test tidy release-tags release-check release

fmt:
	go fix ./...
	gofumpt -l -w .

lint:
	@for m in $(MODULES); do echo "==> lint $$m"; (cd $$m && golangci-lint run ./...) || exit 1; done

test:
	@for m in $(MODULES); do echo "==> test $$m"; (cd $$m && go test -race -shuffle=on ./...) || exit 1; done

tidy:
	@for m in $(MODULES); do echo "==> tidy $$m"; (cd $$m && go mod tidy) || exit 1; done

# Release

release-tags:
	@bash scripts/release-tags.sh $(MODULES)

release-check: release-tags
	goreleaser check

release: release-check
	@test -n "$$TAG" || { echo "Usage: make release TAG=v1.2.3"; exit 1; }
	@git diff-index --quiet HEAD -- || { echo "Working tree is dirty"; exit 1; }
	@git fetch --quiet origin master
	@test "$$(git rev-parse HEAD)" = "$$(git rev-parse FETCH_HEAD)" || \
		{ echo "Check out the tip of origin/master first"; exit 1; }
	gh workflow run release.yml --ref master -f version="$$TAG" -f commit="$$(git rev-parse HEAD)"
