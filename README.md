# Sphere Simple Layout

`sphere-simple-layout` is the smallest official Sphere project template. It
demonstrates the Proto-first HTTP pipeline with the stdx (net/http) engine and
[Silk](https://github.com/wireinject/silk) (a lightweight drop-in alternative to
Wire), without a database, authentication, Swagger, dashboard, provider SDK, or
deployment integration.

## Capabilities

- Protobuf and Buf API contracts.
- Generated HTTP handlers on the stdx (net/http) engine.
- A minimal greet service.
- [Silk](https://github.com/wireinject/silk) (a lightweight alternative to Wire)
  dependency injection.
- Docker and multi-architecture build targets. `make build/docker` does everything
  in the container; `make build/docker-prebuilt` copies in a binary cross-compiled
  on the host, which is much faster but uses the generated code as it is. Both build
  for the architecture of this machine, or for `DOCKER_ARCH`.
  `make build/multi-docker` pushes, so it needs `DOCKER_IMAGE` with a registry.

## Workflow

```shell
make init
make run
```

During development use `make gen/all`, `make check`, and `make build`. Run
`make help` for the exact supported targets. This layout intentionally has no
`gen/docs`, `run/swag`, `gen/db`, or `deploy` target.

## Structure and Ownership

- `proto/**` contains handwritten API contracts.
- `api/**` is generated.
- `internal/service/**` contains service implementations.
- `internal/server/**` contains HTTP construction and route registration.
- `cmd/app` composes the application through Silk (Wire-compatible DI).

Read `.sphere/layout.json` and `AGENTS.md` before extending or synchronizing the
layout. Unclassified paths are project-owned by default. What changed in the template
is at <https://go-sphere.github.io/docs/guides/template-changes/>.

## Generator Versions and Codegen Baseline

`codegen.versions` pins every tool `make install` installs: the go-sphere
protoc plugins, Buf, protoc-gen-go, Swag, Silk (a lightweight alternative to
Wire), golangci-lint, and sphere-cli.
Change versions only there; the Makefile and the codegen scripts both read it.

Generated `api/**` is not committed, so `codegen.sha256` records the SHA-256
of every generated `api/**` file as the tracked regression baseline:

- `make codegen-check` compares the current `api/**` with the baseline. The CI
  workflow runs it right after `make gen/all`.
- `make codegen-verify` regenerates `api/**` with the pinned plugins in a
  temporary tool directory and checks that the generated packages build, that
  generation is idempotent, and that the output matches the baseline. The
  Codegen workflow runs it on every push.
- `make codegen-baseline` rewrites the baseline from the current `api/**`.

After changing Proto files or bumping a generator, run
`make install && make gen/all && make codegen-baseline` and commit
`codegen.sha256` with the change, so reviewers see which generated files
moved. A failing check without such a change means the installed tools do not
match `codegen.versions`.

The baseline's first line, `# module <path>`, names the Go module it was
recorded for: generated code embeds the module path, so a baseline only
matches its own module. `make init` records the baseline last, which gives a
project scaffolded under another module its own; `make codegen-check` asks for
`make codegen-baseline` when go.mod and the baseline disagree. `make init` uses
the committed `buf.lock` as is; refresh it deliberately with `make gen/deps`.

## HTTP Server Limits

`httpsrv.NewServer` takes `httpsrv.Options`, which is embedded in each
server's HTTP config, so these keys sit next to `address` and `cors` in
`api.http` of `config.json`. `0` selects the default and a negative value
disables the limit.

- `read_timeout_seconds` (default 30) bounds reading a whole request, body
  included; `idle_timeout_seconds` (default 120) bounds an idle keep-alive
  connection.
- `max_body_bytes` (default 4 MiB) caps a request body: a request declaring a
  larger Content-Length is answered 413 before its route runs, and reading past
  the cap is answered 413 too.
- `trusted_proxies` lists the reverse proxies (IPs or CIDRs) whose
  `X-Forwarded-For` header is honoured. Set it when the service runs behind a
  proxy: otherwise every client, and every per-IP rate limit, shares the
  proxy's address. An invalid entry fails configuration loading.
- `trust_request_id` (default false) keeps a well-formed `X-Request-ID` sent
  by the caller instead of generating one. Enable it only behind a gateway that
  sets the header: a client that reaches the server directly otherwise chooses
  the ID that appears in the logs.

## License

**sphere-simple-layout** is released under the MIT license. [See LICENSE](LICENSE) for details.
