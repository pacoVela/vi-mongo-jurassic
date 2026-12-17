BUILD_DIR := .build
SVC_NAME := vimongo-jurassic
REPOSITORY := github.com/pacoVela/vi-mongo-jurassic
VERSION ?= $(shell git describe --tags --exact-match 2>/dev/null || echo dev)

.PHONY: build run test test-verbose debug lint snapshot release test-release

all: build run

build:
	go build -ldflags="-s -w -X $(REPOSITORY)/internal/build.Version=$(VERSION)" -o $(BUILD_DIR)/$(SVC_NAME) .

run:
	env $$(cat .env) $(BUILD_DIR)/$(SVC_NAME)

test:
	go test ./...

test-verbose:
	go test -v ./...

debug:
	if [ -f /proc/sys/kernel/yama/ptrace_scope ]; then \
		sudo sysctl kernel.yama.ptrace_scope=0; \
	fi
	go build -gcflags="all=-N -l" -ldflags="-X $(REPOSITORY)/internal/build.Version=$(VERSION)" -o $(BUILD_DIR)/$(SVC_NAME) .
	$(BUILD_DIR)/$(SVC_NAME)

lint:
	golangci-lint run

# Publishing is handled by GitHub Actions on version tags.
release: snapshot

snapshot:
	goreleaser release --snapshot --clean

test-release: snapshot
	cd dist/releases && sha256sum -c checksums.txt
