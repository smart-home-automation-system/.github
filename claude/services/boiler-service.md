# boiler-service

What this service does and its release history, moved out of `organization.md` (2026-11-26) - the detail a task
on this service, or on a service that talks to it, reads first. Its own `CLAUDE.md` and README go deeper. Local port 6007.

## Depends on - read also

- Calls over HTTP: `heating-service`, `water-service`.
- Called by: `api-gateway-service` (and the dashboard through the gateway).
- Broker: alerts to `/notification`.
- **Before a change that touches what crosses these lines, read their files too**: `heating-service.md`, `water-service.md` - and the contracts in `../organization.md`.

## What it does

Drives the furnace and both pumps as relays of one Shelly Pro 4; alerts when that Shelly stops answering (HAS-109).

Since HAS-558 (epic HAS-556) it reads the **power guard** of the Pro 4 in every pass - FURNACE GUARD, a Shelly Plus 1PM
in series before it (`shelly.actor.plus.guard.*`, HTTP RPC by address: no MQTT and no registry entry, on purpose) -
as the last step of the pass, after the furnace, with its own `onErrorResume`. **Read only**: deciding when to cut the
power of a hung Pro 4 is HAS-559 (a dry run), the cut and the check of the return HAS-560, the dashboard HAS-561. The
guard has a monitor of its own (`PowerGuardAvailabilityMonitor`, the rules of the Pro 4 monitor: an alert after 5 min,
a reminder every hour, an info on the return - "The Shelly of the furnace cannot be restarted automatically"), and
`GET /home/boiler/status` shows `powerGuard` (`output`, `lastMessage`), left out until the guard answered once.

## Releases

- **1.5.0** (2026-12-01, HAS-558: the power guard read in every pass and its own availability monitor; Spring Boot
  4.2.0, cholewa-commons 2.0.0 with the RabbitMQ move, smart-home-sdk 1.28.0, shelly-client 2.7.0. Deployed and verified
  the same day: the first pass of the pod read the guard - `output: true`, 43.8 W)
- **1.4.0** (2026-10-23, HAS-306: the control pass bounded at 3 min, cholewa-commons 1.11.0)
