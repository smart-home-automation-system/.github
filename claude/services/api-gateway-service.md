# api-gateway-service

What this service does and its release history, moved out of `organization.md` (2026-11-26) - the detail a task
on this service, or on a service that talks to it, reads first. Its own `CLAUDE.md` and README go deeper. Local port 6200.

## Depends on - read also

- Calls over HTTP: `ai-service`, `aircon-service`, `amx-service`, `appliance-service`, `blinds-service`, `boiler-service`, `database-service`, `energy-service`, `gate-service`, `heating-service`, `light-service`, `media-service`, `presence-service`, `safety-service`, `sauna-service`, `water-service`, `weather-service`.
- Called by: no service (and the dashboard through the gateway).
- Broker: none.
- **Before a change that touches what crosses these lines, read their files too**: `ai-service.md`, `aircon-service.md`, `amx-service.md`, `appliance-service.md`, `blinds-service.md`, `boiler-service.md`, `database-service.md`, `energy-service.md`, `gate-service.md`, `heating-service.md`, `light-service.md`, `media-service.md`, `presence-service.md`, `safety-service.md`, `sauna-service.md`, `water-service.md`, `weather-service.md` - and the contracts in `../organization.md`.

## What it does

Spring Cloud Gateway — the **only** entry point into the cluster from outside; static routes to the services over k8s DNS (see External traffic)

## Releases

- **0.16.0** (2026-12-24, HAS-633, epic HAS-630, PR #22: `GET /weather/rain` added to the allowlist of the weather route - the
  exact path, `GET` alone; Spring Boot 4.2.1 and the Spring Cloud train 2026.0.1, the starter 5.1.1. Image digest
  `sha256:34116e11...`; the pod started cleanly, `GET /home/weather/rain` answered through the ingress, a path below it is
  a 404, the other weather reads and the other routes answer as before. The `HV000271` warning at the start (`routes`) comes from
  Spring Cloud Gateway, not from this repository)
- With 0.16.0, on `main` since 2026-12-14 (tests only): HAS-614 (2026-12-14, PR #21) - `UpstreamConnectionFailureTest`
  waits until the pool metrics show the warm connection idle; Reactor Netty passes the last part of an answer on before
  it releases the connection, so the request after the warm-up could go out on a fresh one (1 warm-up in 375 on a 1-CPU
  Linux container). 50 runs green there.
- 0.15.0 (2026-12-10, HAS-597: route sauna - `/sauna`, `/sauna/**`, every method; with HAS-605 `GET /sauna/events/gen1` of the Gen1 door sensor is the third `GET` with a side effect by design; LF line endings; tidy-maven-plugin 1.5.1. Image digest `sha256:cf92e43e...`; the pod started cleanly, `GET /home/sauna` and its history answered through the ingress, the other routes unchanged)
- 0.14.0 (2026-11-27, HAS-516: route media - `/media`, `/media/**`, every method, the unlock of the amplifier; cholewa-commons 2.0.0; the plugin versions from the Boot parent, tidy-maven-plugin 1.5.0)
- 0.13.0 (2026-11-20, HAS-459: route safety; Spring Boot 4.2.0 and the Spring Cloud train 2026.0.0 - the starter 5.1.0 from its BOM, the hand pin gone
- 0.12.0, 2026-11-18, HAS-447: route gate; cholewa-commons 1.14.0
- 0.11.0, 2026-11-07, HAS-379: route aircon - a 502 with a body until aircon-service runs
- 0.10.0, HAS-325: route energy)
