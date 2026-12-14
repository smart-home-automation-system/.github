# boiler-service

What this service does and its release history, moved out of `organization.md` (2026-11-26) - the detail a task
on this service, or on a service that talks to it, reads first. Its own `CLAUDE.md` and README go deeper. Local port 6007.

## Depends on - read also

- Calls over HTTP: `heating-service`, `water-service`.
- Called by: `api-gateway-service` (and the dashboard through the gateway).
- Broker: alerts to `/notification`.
- Database: `home-automation-boiler` (the history of the furnace, HAS-573), read by HAS-574.
- Read by the dashboard: `GET /home/boiler/status` (HAS-572) and the history of the furnace (HAS-574, for the charts of HAS-575).
- **Before a change that touches what crosses these lines, read their files too**: `heating-service.md`, `water-service.md` - and the contracts in `../organization.md`.

## What it does

Drives the furnace and both pumps as relays of one Shelly Pro 4; alerts when that Shelly stops answering (HAS-109).

Since HAS-558 (epic HAS-556) it reads the **power guard** of the Pro 4 in every pass - FURNACE GUARD, a Shelly Plus 1PM
in series before it (`shelly.actor.plus.guard.*`, HTTP RPC by address: no MQTT and no registry entry, on purpose) -
as the last step of the pass, after the furnace, with its own `onErrorResume`. It is switched by the cut of HAS-560
alone (below); the dashboard is HAS-561. The
guard has a monitor of its own (`PowerGuardAvailabilityMonitor`, the rules of the Pro 4 monitor: an alert after 5 min,
a reminder every hour, an info on the return - "The Shelly of the furnace cannot be restarted automatically"), and
`GET /home/boiler/status` shows `powerGuard` (`output`, `lastMessage`), left out until the guard answered once.

Since HAS-560 (1.7.0) it **cuts the power of a hung Pro 4** for 15 s - one `Switch.Set?id=0&on=false&toggle_after=15`
to the guard, never retried, a warn with the attempt; an info when the Pro 4 answers again, with its silent period; a
guard read off with no own cut in the last minute switched back on with a warn. `boiler.power-guard.enabled` is `true`
in the manifest (`false` - a dry run - by default, so that no run outside the cluster switches the guard); the owner
enabled it on 2026-12-01 without waiting for a real hang to judge the dry run. The rule of HAS-559: a cut is due after 3 passes in a row in which the Pro 4 said nothing
at all to every call (no connection, no answer in time - an error status is a Pro 4 that is alive), with the guard
answering with its relay on in the same pass and the pod up for 5 min; attempts 10 min and 30 min apart, at most 3 per
outage and 6 per 24 h, an outage ending with a pass that proves the Pro 4. A held cut is an INFO line with its reason; the hourly reminder of the
Pro 4 says when the cuts are used up. State in memory. **The Deployment runs one replica with `Recreate`** since
1.6.0: during the rolling update of 1.5.0 two pods drove the same relays for a few seconds.

**The hangs of the Pro 4 stopped with an RC snubber on its output 0** (installed by the owner on 2026-12-02): every hang
had followed a switch-off of the furnace output while the furnace was enabled and idle. Read on 2026-12-14: no hang and
no restart in 11.8 days, where one a day was the rate before, so the cut of HAS-560 has had nothing to do since and
stays as the safety net. A hang seen again is first a question about the snubber. The measurements are in
`deployment-tools/scripts/shelly/devices.md`.

Since HAS-571 (1.8.0, epic HAS-570) it **tells a burning furnace from an enabled one**: output 0 of the Pro 4PM is the
enable input of the furnace, which decides itself whether to fire, and its power tells the two apart (about 1.5 W enabled
and idle, about 12 W burning - the logs of 2026-11-18 - 2026-12-02). The status read it already makes is decoded as
`SwitchStatus` (its `apower` keeps the decimals); burning = output on and `apower` >= `boiler.furnace.burning-from` (8 W,
3-11). `GET /home/boiler/status` carries `furnace.burning` - left out while not known (before the first read, after a
switch-on until the next read) and for the pumps; `false` after a switch-off. Written from an answer alone, so a failed
read or a power cut keeps the last value with its time: **the dashboard (HAS-572) judges it together with the age of
`lastMessageReply.timestamp`**. Not an input of the control pass, no alert.

Since HAS-573 (1.9.0, epic HAS-570) it **stores the states of the furnace** in a database of its own,
`home-automation-boiler` (pool 2 of the 47 connections, Flyway V1): the table `furnace_state` (`id`, `state` - `off` /
`idle` / `burning` / `unknown`, `changed_at` in the local time of the house) gets a row **on a change only**, the state
of every status read of the Pro 4 (one minute) - a failed read is `unknown`, so a hang is never counted as burning or
idle. Stored as the last step of the pass, bounded at 10 s, never failing it; a failed migration at the start is an
ERROR, never a failed start (`Recreate` - the furnace must not wait for its history). Nothing is written when a pod goes
away, so the last row seems to last through its downtime - **HAS-574 (the daily times) takes that into account**. No
backfill: the history starts on 2026-12-09.

Since HAS-574 (1.10.0, epic HAS-570) it **serves the daily times of the furnace** for the charts of the dashboard
(HAS-575), read straight from `furnace_state`: `GET /home/boiler/furnace/days?from=&to=` -
`[{date, enabledMinutes, burningMinutes, unknownMinutes, burnerStarts}]` (whole minutes, enabled = idle + burning, every
period of burning a start of the burner; a period across midnight split, today up to now, a day before the first row or
after today left out, at most 92 days) - and `GET /home/boiler/furnace/history?from=&to=` - `[{start, end, state}]` cut
to the days asked for, the open period ending at now, at most 7 days; outside the bounds 400 `INVALID_PERIOD`. **Nothing
is merged** (owner, 2026-12-09): the toggling burning / idle every 2-3 min while the house heats is real cycling of the
burner - output 0 draws 1.5 W or 12 W, never near the 8 W threshold, and the per-minute energy of the Pro 4 shows each
cycle (about 2 min burning, 3 min idle, about 12 starts an hour); the burning minutes of the rows match that energy within
a few per cent. "Now" comes from the clock of the service - the session of the managed PostgreSQL runs in UTC while
`changed_at` is the local time of the house. The downtime of a pod is not visible (the last row lasts through it) -
accepted.

## Releases

- **1.10.0** (2026-12-09, HAS-574: `GET /home/boiler/furnace/days` and `/furnace/history`, read straight from the rows,
  "now" from the service clock, `INVALID_PERIOD` outside 92 / 7 days; smart-home-sdk 1.31.0. Deployed the same day:
  digest sha256:9feafde9 matches Docker Hub, a clean start; through the gateway 2026-12-09 answered 255 min enabled, 95
  min burning, 43 starts and 89 periods - the 89 rows, 43 of them burning, 255.1 / 94.7 min in SQL)

- **1.9.0** (2026-12-09, HAS-573: the states of the furnace in the database `home-automation-boiler` - `furnace_state`,
  a row on a change only, `unknown` for a failed read; the pool of cholewa-commons, 2 connections - the project split
  30, 33 of 47 with ristretto; `FlywayConfig` lets the start go on after a failed migration; Testcontainers for the
  repository test; the secret `database` got `name-boiler` and `flyway-url-boiler`. Rehearsed on a throwaway SSL
  PostgreSQL 16. Deployed the same day: digest sha256:b90f1108 matches Docker Hub, a clean start, Flyway applied V1 on
  PostgreSQL 17, the first pass stored `burning`)

- **1.8.0** (2026-12-08, HAS-571: `furnace.burning` from the power of output 0, `boiler.furnace.burning-from` 8 W;
  smart-home-sdk 1.30.0, shelly-client 2.8.0, LF line endings by `.gitattributes`. Deployed the same day: digest
  sha256:345cc28f matches Docker Hub, a clean start, the first read of the idle furnace - 1.5 W - answered
  `burning: false`, and the read of 19:16 with the burner on - 12.7 W, pf 0.97 - `burning: true`)

- **1.7.0** (2026-12-01, HAS-560: the cut is real - `Switch.Set?id=0&on=false&toggle_after=15` to the guard, never
  retried, the return of the Pro 4 told as an info with its silent period, a guard found off with no own cut in the
  last minute switched back on with a warn; `boiler.power-guard.enabled` no longer refused, `true` in the manifest
  (`BOILER_POWERGUARD_ENABLED`) - enabled by the owner without waiting for a real hang. Deployed and verified the same
  day: digest sha256:dc82d3f4 matches Docker Hub, a clean start, the first pass read the guard `output: true`)
- **1.6.0** (2026-12-01, HAS-559: the decision when the power of the Pro 4 would be cut, in a dry run - `CallFailure`
  tells a silent call from an answered one, `PowerCutRule` / `PowerCutService` after the reports of the monitors, the
  reminder of the Pro 4 says when the cuts are used up; the Deployment moved to `Recreate`. Deployed and verified the
  same day: digest sha256:9f8f162f matches Docker Hub, a clean start, strategy `Recreate`)
- **1.5.0** (2026-12-01, HAS-558: the power guard read in every pass and its own availability monitor; Spring Boot
  4.2.0, cholewa-commons 2.0.0 with the RabbitMQ move, smart-home-sdk 1.28.0, shelly-client 2.7.0. Deployed and verified
  the same day: the first pass of the pod read the guard - `output: true`, 43.8 W)
- **1.4.0** (2026-10-23, HAS-306: the control pass bounded at 3 min, cholewa-commons 1.11.0)
