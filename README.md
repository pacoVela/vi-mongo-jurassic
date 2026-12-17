<div align="center">
  <img src="./assets/logo/no-background.svg" width="600">
</div>

---

## Vi Mongo Jurassic — MongoDB compatibility

This fork uses the [MongoDB Go driver v1.10.6](https://github.com/mongodb/mongo-go-driver/blob/v1.10.6/README.md#requirements),
which supports MongoDB 2.6 and later. We tested **MongoDB 3.2.17** by listing
collections, browsing documents and counting results. Other server versions
and write operations remain untested. Features that require newer MongoDB
commands may be unavailable on older servers.

Build Jurassic from this checkout with Go 1.22.1 or later:

```sh
go build -o vimongo-jurassic .
./vimongo-jurassic
```

## Installation

Download the archive for your system and `checksums.txt` from the
[Jurassic releases](https://github.com/pacoVela/vi-mongo-jurassic/releases).
Choose `amd64` for Intel/AMD x86-64 or `arm64` for Apple Silicon and other
64-bit ARM systems. Linux and macOS (`darwin`) use tar.gz, Windows uses zip.

Compare the archive's SHA-256 with its entry in `checksums.txt` before extracting.
Use `sha256sum` on Linux, `shasum -a 256` on macOS or `Get-FileHash` in PowerShell.
Put `vimongo-jurassic` (Windows: `vimongo-jurassic.exe`) on your PATH.
Run `vimongo-jurassic --paths` to locate the separate Jurassic configuration.

## Releases

Run `go test ./...` and `make snapshot` with GoReleaser v2 to build all six
archives in `dist/releases/` without publishing. Pushing a SemVer tag such as
`v1.0.0` to this repository runs the tests and publishes the archives and
SHA-256 checksums via GitHub Actions. Tags such as `v1.0.0-rc.1` create
prereleases. The workflow uses the built-in GitHub token.

## Attribution

Based on [Vi Mongo](https://github.com/kopecmaciej/vi-mongo) by kopecmaciej
and contributors, distributed under the Apache License 2.0. See LICENSE and NOTICE.

![aggregations](./assets/aggregations.webp)

## Features

- **Intuitive Navigation**: Vi Mongo's simple, intuitive interface makes it easy
  to navigate and manage your MongoDB databases.
- **Fast switching between databases**: Vi Mongo allows you to fast switch
  between databases.
- **Managing Documents**: Vi Mongo allows you to view, create, update, duplicate
  and delete documents in your databases with ease. Supports both inline editing
  and full document editing in your preferred external editor.
- **JSON Export**: Export the current page or every document matching the active
  query as a pretty-printed or compact JSON array while preserving MongoDB BSON
  types with Extended JSON.
- **Managing Collections**: Vi Mongo provides a simple way to manage your
  collections, including the ability to create, delete, and rename collections.
- **Aggregation Pipelines**: Built-in aggregation pipeline builder with
  stage management (add, edit, delete, reorder), pipeline execution, and results
  displayed in table or JSON view.
- **Autocomplete**: Vi Mongo offers an autocomplete feature that suggests
  collection names, database names, MongoDB commands, and aggregation pipeline
  operators as you type.
- **Query History**: Vi Mongo keeps track of your query history, allowing you to
  easily access and reuse previous queries.
- **Mongosh Syntax Support**: Vi Mongo supports standard MongoDB Shell
  (mongosh) syntax, including regex literals (`/pattern/flags`), `ISODate()`,
  `NumberInt()`, `NumberLong()`, and `NumberDecimal()` helper functions.
- **YAML Keybindings**: Fully customizable keybindings via `keybindings.yaml`,
  with automatic migration from older JSON format.
- **Multiple Styles**: Vi Mongo supports multiple color schemes, they can be
  selected in config file or add/modify easily.
- **Environment Variable URIs**: Connection URLs can reference environment
  variables (e.g. `$MONGODB_URI`), making it safe to commit config files to
  version control. Passwords can do the same with `${VAR}` (braces required,
  e.g. `mongodb://user:${MONGO_PASS}@host`).

## Contributing

Report issues and propose changes in the
[Jurassic repository](https://github.com/pacoVela/vi-mongo-jurassic/issues).
Please include tests where possible.
