# sauna-service

What this service does and its release history - the detail a task on this service, or on a service that talks to it,
reads first. Its own `CLAUDE.md` and README go deeper. Local port 6019.

## Depends on - read also

- Calls over HTTP: nothing yet. To come (epic HAS-588): the probe of the cabin (registry 138, a Shelly 1 with the add-on,
  Gen1, `ShellyGen1Client`, HAS-592) and the preheat plug of the vestibule (SAUNA PREHEAT, `ShellyRpcClient`, HAS-595)
  on the LAN; `database-service` for the household profiles (HAS-593 / HAS-595); `energy-service` for the load shedding
  (HAS-596); `light-service` for the colours of the lights 127 and 128 under the command source `sauna` (HAS-604,
  HAS-606).
- Called by: nothing yet. `api-gateway-service` routes `/sauna`, `/sauna/**` from HAS-597, the dashboard reads it from
  HAS-599; the Gen1 door sensor of the sauna building will call `GET /home/sauna/events/gen1` (HAS-605).
- Broker: one connection, auto-configured, to `/notification` (user `notification`) for `cholewaNotificationPublisher`
  of `cholewa-commons` - the technical channel and, from HAS-594, the household events `sauna started` / `sauna ready`
  / `sauna heating stalled` (`smart-home-sdk` 1.31.0, worded by notification-service 0.20.0). No `/device` listener.
- Database: `home-automation-sauna` (since 0.1.0, HAS-591), pool 2, Flyway (`name-sauna` and `flyway-url-sauna` of the
  secret `database`).
- **Before a change that touches what crosses these lines, read their files too**: `notification-service.md`,
  `heating-service.md` (the sauna leaves it with HAS-601), `api-gateway-service.md`, `light-service.md`,
  `energy-service.md`, `web-application.md` - and the contracts in `../organization.md`.

## What it does

The wood-fired sauna of the house, an isolated function of its own (owner, 2026-12-07; epic HAS-588). Scaffolded in
HAS-591 from `water-service` (the `new-service` skill), in the shape of `boiler-service` for the broker and the database:
Actuator only, no endpoint of its own, nothing read, scheduled or published yet. Base path `/home/sauna`.

- Spring Boot 4.2.0, Java 21; `cholewa-commons` 2.0.0, `smart-home-sdk` 1.31.0, `shelly-client` 2.8.0 (its three beans
  registered, none used yet).
- **`Recreate`, never scaled** (`deployment-tools/workshop/sauna-service.yaml`): the open session and the preheat to come
  are the state of one instance.
- Neither password has a default (`rabbitmq-password`, `database-password` - `cholewa.required-properties`).
- Flyway V1 is an empty baseline - its first run in the cluster (2026-12-09) proved the grant on the schema `public`.
- `SaunaServiceApplicationTest` pins the ports and probes, the sampling, the pool, the required properties, the
  publisher settings, the single `RabbitOperations` and the connection named after the pod.
- The plan of the epic: the probe and its history (HAS-592), the sessions (HAS-593), the messages (HAS-594), the preheat
  (HAS-595, HAS-596), the gateway route (HAS-597), the dashboard view (HAS-599) and its camera (HAS-598, HAS-600), the
  sauna out of heating-service (HAS-601), the forecast of "ready at" (HAS-602), the vestibule temperature (HAS-603), the
  door sensor (HAS-605), the lights following the cabin (HAS-606).

## Releases

- **0.1.0** (2026-12-09, HAS-591: the scaffold - Actuator only; the database `home-automation-sauna` with an empty V1,
  pool 2; one broker connection to `/notification`; image digest `sha256:d68a2509...`, the pod started cleanly).
