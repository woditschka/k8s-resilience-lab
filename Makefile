# The lab's checks as one command, and the targets it sequences.
#
# `make ci` is the one command that decides whether the lab is sound. The gate
# command in scripts/layout.toml [gate] runs the same targets through
# scripts/stack.sh, so a target added to ci is bound there too.
#
# golangci-lint is a released binary, never `go run`: upstream discourages `go run`
# because it builds the linter against this module's Go version instead of the
# tested release. The binary on PATH wins (Homebrew, or the install script pointed
# there); GOPATH/bin is the fallback.

GOLANGCI_LINT := $(or $(shell command -v golangci-lint 2>/dev/null),$(shell go env GOPATH)/bin/golangci-lint)

# Module path prefixes of the prohibited dependency classes, one group per class.
PROHIBITED_IMPORTS := \
	github.com/onsi/gomega \
	github.com/stretchr/testify \
	github.com/golang/mock \
	go.uber.org/mock \
	github.com/vektra/mockery \
	github.com/testcontainers/testcontainers-go \
	github.com/docker/docker \
	github.com/docker/cli \
	sigs.k8s.io/controller-runtime \
	k8s.io/kubectl

.PHONY: ci run interactive demo tidy-check fmt fmt-check vet lint lint-fix deps-check test test-unit test-integration test-race build vuln-check

ci: tidy-check fmt-check vet lint deps-check test build

# run starts the lab: every Scenario, each on a Simulated Cluster of its own.
# The lab's flags pass through ARGS, as in `make run ARGS="--whole-timeline"`.
run:
	go run ./cmd/lab $(ARGS)

# interactive holds one Scenario's Simulated Cluster and serves the Live view,
# as in `make interactive SCENARIO=a-node-that-stops-responding`.
interactive:
	@if [ -z "$(SCENARIO)" ]; then \
		echo "interactive: name the Scenario to hold, as in: make interactive SCENARIO=a-node-that-stops-responding"; \
		exit 2; \
	fi
	go run ./cmd/lab $(ARGS) --interactive $(SCENARIO)

# demo is an interactive run of a-zone-that-responds-again-under-a-descheduler,
# or of the Scenario named in SCENARIO, that opens its Live view in the browser.
# Every line the lab prints passes through the loop below; the one naming the
# Live view goes to xdg-open, or open, once. xdg-open comes first because on
# some Linux machines open is openvt. With neither on the machine the
# address stays on the terminal. The loop ignores the interrupt and reads until
# the lab closes its output, so the lab alone handles Ctrl-C and removes its
# cluster before the loop ends. Only the loopback address with a numeric port
# reaches the opener. Bash runs the recipe for pipefail, so a Finding fails make.
DEMO_SCENARIO := a-zone-that-responds-again-under-a-descheduler
LIVE_VIEW_LINE := ^Live view:[[:space:]]+(http://127\.0\.0\.1:[0-9]+/)$$

demo: SHELL := bash
demo:
	@set -o pipefail; \
	go run ./cmd/lab $(ARGS) --interactive $(or $(SCENARIO),$(DEMO_SCENARIO)) | ( \
		trap '' INT; \
		opened=; \
		pattern='$(LIVE_VIEW_LINE)'; \
		while IFS= read -r line || [ -n "$$line" ]; do \
			printf '%s\n' "$$line"; \
			if [ -z "$$opened" ] && [[ "$$line" =~ $$pattern ]]; then \
				opened=1; \
				opener=$$(command -v xdg-open || command -v open || true); \
				if [ -n "$$opener" ]; then "$$opener" "$${BASH_REMATCH[1]}" >/dev/null 2>&1 & fi; \
			fi; \
		done )

tidy-check:
	go mod tidy -diff

fmt:
	go fmt ./...

fmt-check:
	@unformatted=$$(gofmt -l cmd internal scenarios); \
	if [ -n "$$unformatted" ]; then \
		echo "fmt-check: these files are not gofmt-clean:"; \
		printf '%s\n' "$$unformatted" | sed 's/^/  /'; \
		exit 1; \
	fi

vet:
	go vet ./...

lint:
	$(GOLANGCI_LINT) run

lint-fix:
	$(GOLANGCI_LINT) run --fix

deps-check:
	@compiled=$$(go list -deps -test ./...) || exit 1; \
	status=0; \
	for prefix in $(PROHIBITED_IMPORTS); do \
		offenders=$$(printf '%s\n' "$$compiled" | grep -e "^$$prefix$$" -e "^$$prefix/" || true); \
		if [ -n "$$offenders" ]; then \
			echo "deps-check: prohibited dependency:"; \
			printf '%s\n' "$$offenders" | sed 's/^/  /'; \
			status=1; \
		fi; \
	done; \
	exit $$status

# The gate's test check runs every test once, under the race detector. The lab's
# subject is the order in which a control plane reacts, and the detector's slower
# timing is the regime a wrong order shows in.
#
# The tests divide at the container engine by build constraint: a test file
# needing the engine carries `//go:build !unit`, one needing none
# `//go:build !integration`. test-unit compiles the second kind alone and starts
# no Simulated Cluster, test-integration the first kind alone, and test runs
# both. A build with no tag compiles every file, so vet, lint and the dependency
# check see both kinds.
test: test-unit test-integration

# The check asserts no toolchain prerequisite of its own: no CGO_ENABLED test, no
# search for a C compiler and no operating-system branch, because each of those is
# a second rule about where the detector needs a compiler and macOS needs none.
# The Go toolchain refuses where the detector needs cgo and a compiler it cannot
# find; that refusal is this failure.
define RACE_REFUSED
refused=$$?; \
echo "$@: the tests must pass under the race detector"; \
echo "  if the Go toolchain refused the detector above, it needs cgo and a C compiler:"; \
echo "    Debian, Ubuntu: sudo apt-get install gcc"; \
echo "    Fedora, RHEL:   sudo dnf install gcc"; \
echo "  macOS needs neither"; \
exit $$refused
endef

test-unit:
	@go test -race -tags unit ./... || { $(RACE_REFUSED); }

# The run states a timeout of its own, above what a cluster-backed package takes
# for every Scenario the lab ships: a package running the lab pays one container
# start per Scenario per case, so Go's own per-package default would fail the gate
# on the clock as Scenarios are added. Every wait the lab makes is bounded by a
# timeout of its own, so the default guards nothing.
#
# The tests needing a Simulated Cluster run in parallel, at most two at a time,
# one package after another, which bounds how many clusters the gate asks of the
# engine at once. Packages tested side by side multiply that bound, and the
# engine then drops requests.
test-integration:
	@go test -race -tags integration -p 1 -parallel 2 -timeout 30m ./... || { $(RACE_REFUSED); }

# vuln-check scans the code the lab calls, dependencies and standard library, for
# known vulnerabilities, with govulncheck pinned in tools.mod apart from the lab's
# own module. It needs the network, so the workflow runs it and the gate does not.
vuln-check:
	go tool -modfile=tools.mod govulncheck ./...

# test-race is an alias for the detector run.
# The gate's own test check is that run, so the two names are one target.
test-race: test

build:
	go build ./...
