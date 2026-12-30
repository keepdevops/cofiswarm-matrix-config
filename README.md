# cofiswarm-matrix-config

Standalone C++ HTTP service that owns a Cofiswarm `swarm-config.json` file (GET/PUT with shallow validation).

## What it does

`cofiswarm-matrix-config` is a small HTTP server built from `cpp_core/src/config_service_main.cpp`. It binds to `0.0.0.0` and exposes:

| Method | Path | Behavior |
| --- | --- | --- |
| `GET` | `/health` | Returns `{"status":"ok"}` |
| `GET` | `/api/v1/config` | Reads and returns the JSON config file |
| `PUT` | `/api/v1/config` | Validates, then atomically writes the JSON body to the config file |

`PUT` validation (`config_service_handlers.h`) requires a JSON object with an `agents` array of objects that each have a string `name`. If `coordinator` is present, it must be an object. Writes go to `<path>.tmp` then `rename` onto the target path.

The binary path is `--config` (required). Port defaults to `8011`, overridable with `--port` or `MATRIX_CONFIG_SERVICE_PORT`.

## How it fits in Cofiswarm

[Part of Cofiswarm](https://keepdevops.github.io/cofiswarm-desktop/). Cofiswarm components are self-supporting modules of the larger application; this repo is the matrix-config service that stores and serves the swarm agent configuration document.

Author: Bret Kuhne, Coficube LLC.

## Requirements

- A C++17 compiler available as `c++` on `PATH` (the build script invokes `c++`)
- POSIX threads (`-pthread`)
- `make` (optional; you can run `./scripts/build.sh` directly)
- `curl` (optional; used below to exercise the HTTP API)

## Install / build

```bash
make build
```

That runs `./scripts/build.sh`, which compiles `cpp_core/src/config_service_main.cpp` (plus vendored `httplib.h` and `json.hpp`) into `bin/cofiswarm-matrix-config`.

Verified on this machine:

```text
$ make build
./scripts/build.sh
built .../bin/cofiswarm-matrix-config
```

Layout sanity check (directory skeleton under `test/standalone/`):

```bash
make test
# equivalent:
./test/scripts/assert-layout.sh matrix-config
```

```text
ok: standalone layout for matrix-config
```

## Usage

Create a config file, then start the service:

```bash
mkdir -p /tmp/matrix-config-test
cat > /tmp/matrix-config-test/swarm-config.json <<'EOF'
{
  "agents": [
    {"name": "architect"},
    {"name": "programmer"}
  ],
  "coordinator": {
    "mode": "pipeline"
  }
}
EOF

./bin/cofiswarm-matrix-config --config /tmp/matrix-config-test/swarm-config.json --port 8011
```

Without `--config`, the process prints usage and exits `1` (the usage string still says `matrix_config_service`; the built binary name is `cofiswarm-matrix-config`).

Example calls (verified against a running instance):

```bash
curl -sS http://127.0.0.1:8011/health
# {"status":"ok"}

curl -sS http://127.0.0.1:8011/api/v1/config
# {"agents":[{"name":"architect"},{"name":"programmer"}],"coordinator":{"mode":"pipeline"}}

curl -sS -X PUT http://127.0.0.1:8011/api/v1/config \
  -H 'Content-Type: application/json' \
  -d '{"agents":[{"name":"reviewer"},{"name":"tester"}],"coordinator":{}}'
# {"ok":true}
```

Port via environment (also verified):

```bash
MATRIX_CONFIG_SERVICE_PORT=18012 \
  ./bin/cofiswarm-matrix-config --config /tmp/matrix-config-test/swarm-config.json
```

## Configuration

| Source | Meaning |
| --- | --- |
| `--config PATH` | Required path to `swarm-config.json` |
| `--port N` | Listen port (default `8011`) |
| `MATRIX_CONFIG_SERVICE_PORT` | Same as `--port` if the flag is omitted; CLI `--port` wins when both are set |

`configs/matrix-config.env.example` documents:

```bash
MATRIX_CONFIG_SERVICE_PORT=8011
COFISWARM_CONFIG_PATH=~/cofiswarm/home/config/cofiswarm/config/swarm-config.json
```

`MATRIX_CONFIG_SERVICE_PORT` is read by the service. `COFISWARM_CONFIG_PATH` is **not** read by the C++ binary today; the file path must be passed with `--config`.

Responses set `Access-Control-Allow-Origin: *`. There is no authentication.

`test/scripts/env.sh` exports an XDG-shaped sandbox under `test/standalone/` for integration tests. The service itself does not resolve config via `XDG_*`; it only uses the `--config` path.

## Status / limitations

- **Working:** build, listen, `/health`, GET/PUT `/api/v1/config`, shallow PUT validation, atomic write via temp file + rename, layout assert script.
- **Shallow validation only:** no coordinator mode registry or deeper schema checks (stated in the source comments). Invalid `agents` / `coordinator` shapes return HTTP 400; unreadable config on GET returns HTTP 404; write failures return HTTP 500.
- **No auth / binds all interfaces:** listens on `0.0.0.0`; suitable for trusted local use, not an exposed multi-tenant API.
- **Env example drift:** `COFISWARM_CONFIG_PATH` in `configs/matrix-config.env.example` is unused by the binary.
- **Naming drift:** stderr usage text says `matrix_config_service`; installed binary is `bin/cofiswarm-matrix-config`.
- **Tests:** `make test` only checks the standalone directory layout. There are no automated HTTP or unit tests in this repo.
- **Vendored deps:** cpp-httplib (`httplib.h`, MIT) and nlohmann/json (`json.hpp`, MIT) are checked in under `cpp_core/src/`.

## License

Apache License 2.0. See [LICENSE](LICENSE).

Copyright 2026 Bret Kuhne, Coficube LLC.

Vendored third-party headers under `cpp_core/src/` remain under their upstream MIT licenses (cpp-httplib, nlohmann/json).
