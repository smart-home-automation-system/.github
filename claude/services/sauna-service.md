# sauna-service

What this service does and its release history - the detail a task on this service, or on a service that talks to it,
reads first. Its own `CLAUDE.md` and README go deeper. Local port 6019.

## Depends on - read also

- Calls over HTTP: the probe of the cabin (registry 138, a Shelly 1 with the add-on, Gen1, `ShellyGen1Client`, `GET /status`
  every 30 s - since 0.2.0, HAS-592); `database-service` for the household profiles (`GET /home/household/profiles`, the
  member who ends a session by hand - since 0.3.0, HAS-593); the preheat plug of the vestibule (SAUNA PREHEAT, a Plus
  Plug S, `ShellyRpcClient` `Switch.GetStatus` every 30 s and `Switch.Set` with `toggle_after` - since 0.5.0, HAS-595;
  **energy-service is a second writer of that plug**: its load shedding switches it off and back on without a timer).
  `energy-service` for its load shedding (`GET /home/energy/status`, `shedding.active`, read only when the automation
  is about to switch the preheat on - since 0.6.0, HAS-596). `light-service` >= 0.16.0 for the lights 127 (SAUNA MAIN) and 128 (SAUNA COOLING) under the command source `sauna`
  (`GET /home/light/{id}`, `POST /home/light/{id}/color`, `POST /home/light/{id}?turn=off` - since 0.9.0, HAS-606; read only when a command is due or every 30 s since 0.9.1). The BTHome gateway SANCTUM BOOK (a 1PM Gen3) for the
  vestibule thermometer (a BLU H&T, registry 165): `Shelly.GetComponents` page by page every minute - since 0.10.0,
  HAS-603; env `sauna-vestibule-gateway-address` and `sauna-vestibule-sensor` (its Bluetooth address), both required.
- Called by: `api-gateway-service` (0.15.0, HAS-597: `/sauna`, `/sauna/**`, every method) - `GET /home/sauna` and
  `GET /home/sauna/temperature/history` answer through the ingress since 2026-12-10, the session reads and `POST
  /home/sauna/session/end` since 0.3.0, `POST /home/sauna/preheat` since 0.5.0, `PUT /home/sauna/preheat/automation` since 0.6.0; the dashboard reads them from HAS-599; the Gen1 door sensor of the sauna building (SAUNA ENTRANCE, not in the
  registry) calls `GET /home/sauna/events/gen1?event=open|close` through the gateway since 0.7.0 (HAS-605) - the third
  `GET` with a side effect.
- Broker: one connection, auto-configured, to `/notification` (user `notification`) for `cholewaNotificationPublisher`
  of `cholewa-commons` - the technical channel and, from HAS-594, the household events `sauna started` / `sauna ready`
  / `sauna heating stalled` (since 0.4.0; `smart-home-sdk` 1.31.0, worded by notification-service 0.20.0). No `/device` listener.
- Database: `home-automation-sauna` (since 0.1.0, HAS-591; V2 `cabin_temperature` since 0.2.0, V3 `sauna_session` since 0.3.0, V4 the told flags since 0.4.0, V5 `sauna_preheat` since 0.5.0, V6 `sauna_preheat_automation` since 0.6.0, V7 `sauna_door_event` since 0.7.0, V8 `vestibule_temperature` since 0.10.0), pool 2, Flyway (`name-sauna` and `flyway-url-sauna` of the
  secret `database`).
- **Before a change that touches what crosses these lines, read their files too**: `notification-service.md`,
  `heating-service.md` (the sauna leaves it with HAS-601), `api-gateway-service.md`, `light-service.md`,
  `energy-service.md`, `web-application.md` - and the contracts in `../organization.md`.

## What it does

The wood-fired sauna of the house, an isolated function of its own (owner, 2026-12-07; epic HAS-588). Scaffolded in
HAS-591 from `water-service` (the `new-service` skill), in the shape of `boiler-service` for the broker and the database.
Base path `/home/sauna`.

- **The cabin probe (0.2.0, HAS-592)**: the DS18B20 read every 30 s (sensor 0 of `ext_temperature`, refused outside
  -55..125 C); a failed read keeps the last reading. The address `sauna-probe-address` is plain env of the manifest,
  required. `GET /home/sauna` answers `temperature`, `measuredAt` (left out while unknown) and `stale` (no reading
  for 3 min or none) from memory.
- **The history**: `cabin_temperature` gets a row on a change of 0.2 C or every 10 min (after a failed store the next
  reading whatever it is), retention 365 d deleted nightly at 03:40. `GET /home/sauna/temperature/history?from=&to=`
  (wall-clock `yyyy-MM-ddTHH:mm:ss`, at most 31 days) answers `bucketSeconds` and `points[{at, avg, min, max}]` -
  buckets of 60 s up to 12 h, 300 s up to 2 days, 1800 s up to 8 days, 7200 s beyond; 400 `INVALID_RANGE` (code pinned,
  for the dashboard). `HistoryRange` is a copy of the rules of heating-, water- and weather-service with the 1-min
  bucket added.
- **The silence of the probe**: one alert on the technical channel after 10 min of failed passes, one info on its return
  (a silence whose alert never got through told with the return).
- **The sessions (0.3.0, HAS-593)**: decided by `SessionRules` from every accepted reading - start on a rise of 3 C
  within 10 min (readings since the last end), ready above 65 C, ended after 10 min below 62 C (`cooled`) or, never ready,
  after 90 min without a new maximum (`abandoned`); an end from outside (`dashboard`; `lights` later) closes
  now, and while the cabin stays at 50 C or more a rise reopens the same row (a cooled session never). One row a session
  in `sauna_session`, at most one open; memory changes only after a store and is read back from the database after a
  failed, timed-out or cancelled write. `GET /home/sauna` carries `session` (`state` heating / ready, `startedAt`,
  `readyAt`, `peak`) while one is open; `POST /home/sauna/session/end?source=dashboard&member=` 202, 409 `NO_SESSION`,
  400 `UNKNOWN_MEMBER`, 503 `REGISTRY_UNAVAILABLE` (the member checked to exist, never by role); `GET
  /home/sauna/sessions?from=&to=` (at most 366 days, 400 `INVALID_RANGE`) and `GET /home/sauna/statistics` (per month
  and total). Validated against the recorded cabin history of heating-service (2026-11-02..12-09): exactly the three
  real sessions. The household profiles client is the fourth copy (appliance, gate, media).
- **The household told (0.4.0, HAS-594)**: `sauna started` at the start, `sauna ready` at the first reading above
  the threshold, `sauna heating stalled` while heating and not ready with no new maximum for 20 min
  (`sauna.session.stalled-after`) - category `household`, every member, each once a session, in order and none after
  one the broker did not confirm. Marked told only on the confirm of the broker (publish cut off after 3 s), in memory
  and on the row (`told_started` / `told_ready` / `told_stalled`, V4 - ORed, never cleared; the rows before V4 count as
  told). A restart before the flag is stored tells it again (a duplicate, never a silence). `subject` `Sauna`,
  `deviceId` 138, `room` `sauna`, `reminder` 0. Nothing is told for the end. Replayed on the recorded cabin: 28.11
  started, stalled 19:35, ready 20:16; 29.11 and 07.12 started and ready. Accepted (owner, 2026-12-10): after a restart a
  reopened session never ready counts its stall from its old peak. `HouseholdNotifier` is a copy of heating-service.
- **The preheat plug (0.5.0, HAS-595)**: read every 30 s (`preheat` in `GET /home/sauna`: `reachable` - false when the
  plug did not answer or its reading is older than 2 min, never off -, `on`, `power`, `safetyOffAt`, and for an open
  preheat `since`, `reason`, `endsAt`); `POST /home/sauna/preheat?state=on|off&source=dashboard&member=` 202, sent once,
  one at a time, 503 `PREHEAT_UNREACHABLE`, 400 `INVALID_STATE`, the member codes of the end of a session. **Every on
  carries `toggle_after` 2 h 15 min** (`sauna.preheat.safety-off`) kept by the plug - the device-wide `auto_off` stays
  false; a preheat by hand ends after 2 h (`sauna.preheat.without-session`) while no session is
  open, a second on renews the timer and keeps the start; a plug seen off does not end it. `sauna_preheat` (V5) holds
  one open row at most, reason `manual` / `session` (the latter for HAS-596). **The guard** (owner, 2026-12-10): a plug on
  above 100 W with no timer and no preheat open is switched off once and told on the technical channel. Proven
  2026-12-10: the first on through the API put an 8100 s timer on the plug and the preheat into `GET /home/sauna`.
- **The preheat with the session (0.6.0, HAS-596)**: `PreheatRules` (pure) in every pass of the plug - on at the start
  of a session and at a reopened one (a preheat of reason `session`; a preheat by hand running is kept), the safety timer
  renewed every hour, off at the end whatever ended it (the open preheat ends `session`). Never on during the load
  shedding of energy-service, nor while it does not answer. An unconfirmed command is sent again after 1 min, three sends
  at most. The switch `PUT /home/sauna/preheat/automation {"enabled"}` (V6, on by default; 400 `INVALID_AUTOMATION`),
  `preheat.automation {enabled, automatic}` in `GET /home/sauna`. **`sauna.preheat.automatic`** (env
  `sauna-preheat-automatic`) gates the sending: false, the rules decide and log only. **True in the manifest since HAS-613**
  (2026-12-20, no new image): the owner moved the sauna camera off the plug to a socket of its own, so the plug feeds only
  the fan heater (idle 0 W with the heater off, about 1.85-1.94 kW running - the camera had drawn a steady 3.1 W). Replayed on the recorded
  sessions: on 28.11 18:32 / off 20:54, 29.11 19:42 / 23:14, 07.12 19:22 / 23:07 (21:20 with the end by hand).
- **The entrance door (0.7.0, HAS-605)**: the Shelly Door/Window 2 of the sauna building calls `GET
  /home/sauna/events/gen1?event=open|close` (204, 400 for any other event); every report is a row of `sauna_door_event`
  (V7, the time it arrived and the state) and `door {state, changedAt}` in `GET /home/sauna` (left out until the first
  report, the last one read back after a start). **End rule (c)**: after ready, a session whose door was heard since its
  start (or reopening) ends once the door stayed silent for `sauna.session.door-silent` (45 min) with no new maximum -
  `ended_at` the last report (never before `ready_at`), `ended_by` `door`; the cooling is judged first, a session with no
  door report is left to it. After a restart the last report counts only when it came after the start and less than 45
  min ago (a reopened session is not ended again at once). No silence alert - it speaks only on a move. Replayed on 7.12:
  ended 22:03 with `ended_at` 21:18 (by cooling alone 23:07). **What the sensor sends** (seen 2026-12-12, details in
  `deployment-tools/scripts/shelly/devices.md`): an open goes to the action of its light level, so `dark_url` and
  `twilight_url` carry `event=open` too; a quick open and close sends only the close; a close in the same wake as an
  open comes 11 times about 5 s apart - accepted (owner, 2026-12-12): each is stored and moves `changedAt`, the end of a
  session moves by under a minute.
- **The forecast of "ready at" (0.8.0, HAS-602)**: `session.readyForecastAt` in `GET /home/sauna` - the rise from the
  last reading at or before 5 min ago to the last one carried on to 65 C; only for a heating session, the cabin at 20 C
  or more, no reading of the window below the one before it, at least 1 C a minute, and never while the cabin is
  stale (left out otherwise). The numbers are constants tuned on the recorded sessions, not properties. Replayed on
  every reading of the six recorded sessions (28.11, 29.11, 07.12, 10.12, 11.12, 13.12): never more than 5 min off in
  the last 10 min before ready (worst 3.9 min); the table is in the README. The outside temperature is not used - a
  session in a hard frost is added to the fixture when one comes. No new table, property, env or secret.
- **The vestibule thermometer (0.10.0, HAS-603)**: the `bthomesensor` of the gateway whose `addr` is the sensor and
  `obj_id` 0x45 (never its component id, which a new add changes), its `value` and `last_updated_ts` (when the gateway
  heard the packet, never later than the read); a reading not newer than the last is not taken again. `vestibule
  {temperature, measuredAt, stale}` in `GET /home/sauna` (left out until the first reading, `stale` after 5 min) and
  `vestibule_temperature` (V8, the rules of `cabin_temperature`), `GET /home/sauna/vestibule/temperature/history`
  as the history of the cabin. A failed read keeps the last reading (WARN once, INFO on the return); **no silence
  alert, nothing acts on it** - the fan heater has its own thermostat, the preheat rule does not use it.
- **The lights follow the cabin (0.9.0, reworked in 0.9.1, HAS-606)**: `LightRules` (pure) and `SaunaLights` (a pass for
  every reading of the probe, a pass every 30 s as the backstop, and the door). The probe is read every 5 s since 0.9.1;
  the history and the sessions still take a reading every 30 s. White below 40 C (255/255/255 in both at 100 since
  0.9.1), then 41 hues every 1 C from blue (240) to red (0) at 80 C - the cabin at brightness 1, the vestibule at 100;
  the white channel always 0 (plain RGB strips); a new band once a reading is 0.5 C past an edge of the band shown.
  During a session both lights are lit at its start, at a new band and every 20 min (below the auto_off of 1800 s of
  both RGBW2, which stays the safety); while a session is open the lights are read from light-service when a command is
  due or every 30 s. Off once at its end - but not at an end by the door (owner, 2026-12-14: the door rule cannot tell
  an empty sauna from people sitting quietly; the auto_off ends the lights). An opening of the door lights them, session
  or not. A light switched off by someone else is held off until the next opening or until it is switched on again, and
  never ends the session (the end rule (b) by the lights is not built). All in memory. `sauna.lights.automatic` (env
  `sauna-lights-automatic`) true from the first rollout (owner, 2026-12-14). Both RGBW2 fade over 500 ms (their
  `transition`, set by the shelly-manager session on 2026-12-14, 3000 before). The Shelly cloud scenes (six colours,
  LIGHT ON, LIGHT COOLING) were disabled, not deleted, before the rollout (`deployment-tools/scripts/shelly/devices.md`).
  No migration, no secret.

- Spring Boot 4.2.1 (since HAS-613), Java 21; `cholewa-commons` 2.0.0, `smart-home-sdk` 1.31.0, `shelly-client` 2.9.0 (its three beans
  registered, `ShellyGen1Client` for the probe, `ShellyRpcClient` for the preheat plug).
- **`Recreate`, never scaled** (`deployment-tools/workshop/sauna-service.yaml`): the open session and the preheat to come
  are the state of one instance.
- Neither password has a default (`rabbitmq-password`, `database-password` - `cholewa.required-properties`).
- Flyway V1 is an empty baseline - its first run in the cluster (2026-12-09) proved the grant on the schema `public`.
- `SaunaServiceApplicationTest` pins the ports and probes, the sampling, the pool, the required properties, the
  publisher settings, the single `RabbitOperations` and the connection named after the pod.
- The plan of the epic: the probe and its history (HAS-592), the sessions (HAS-593), the messages (HAS-594), the preheat
  (HAS-595, HAS-596), the gateway route (HAS-597), the dashboard view (HAS-599) and its camera (HAS-598, HAS-600), the
  sauna out of heating-service (HAS-601, heating-service 1.25.0, 2026-12-12), the forecast of "ready at" (HAS-602), the vestibule temperature (HAS-603), the
  door sensor (HAS-605), the lights following the cabin (HAS-606).

## Releases

- **0.1.0** (2026-12-09, HAS-591: the scaffold - Actuator only; the database `home-automation-sauna` with an empty V1,
  pool 2; one broker connection to `/notification`; image digest `sha256:d68a2509...`, the pod started cleanly).
- **0.2.0** (2026-12-10, HAS-592: the cabin probe read every 30 s, its history (V2 `cabin_temperature`, 365 d), `GET
  /home/sauna` and `GET /home/sauna/temperature/history`, the 10-min silence alert; new env `sauna-probe-address`.
  Image digest `sha256:2d0cd0df...`; the pod started cleanly, V2 applied, the first reading 0.38 C stored - the same
  value the probe answered directly).
- **0.3.0** (2026-12-10, HAS-593: the sessions - V3 `sauna_session`, the end by hand from the dashboard, the session
  reads and statistics, the open session in `GET /home/sauna`; calls database-service for the household profiles. V3
  rehearsed on an SSL PostgreSQL (0.2.0 applied V1-V2, the new build V3 as a non-owner, a second start migrated nothing,
  R2DBC over TLSv1.3). Image digest `sha256:2d6001f2...`; the pod started cleanly, V3 applied, the sessions read back
  "none open", the reads answer through the gateway).
- **0.4.0** (2026-12-10, HAS-594: the household told of a session - `sauna started`, `sauna ready`, `sauna heating
  stalled`, V4 the told flags on `sauna_session`; new property `sauna.session.stalled-after` (20m), the probe pass
  bounded at 29 s. V4 rehearsed on an SSL PostgreSQL (0.3.0 applied V1-V3, an open row, the new build V4 as a non-owner
  - the row read back told). The first release run failed on a 429 of Maven Central, its rerun passed. Image digest
  `sha256:1ce64527...`; the pod started cleanly, V4 applied, the probe read 1.62 C after the start).
- **0.5.0** (2026-12-10, HAS-595: the preheat plug - its state in `GET /home/sauna`, `POST /home/sauna/preheat` with the
  safety timer, the end of a preheat by hand after 2 h, the guard; V5 `sauna_preheat`; new env `sauna-preheat-address`;
  `shelly-client` 2.9.0. V5 rehearsed on an SSL PostgreSQL (0.4.0 applied V1-V4, the new build V5 as a non-owner, a
  second start read the open preheat back over TLSv1.3). Image digest `sha256:c6202d01...`; the pod started cleanly, V5
  applied, the plug read on at 3 W (the camera); the first on took (timer 8100 s on the plug)).
- **0.6.0** (2026-12-10, HAS-596: the preheat switched with the session, never on during the load shedding; the switch
  `PUT /home/sauna/preheat/automation` and `preheat.automation`; V6 `sauna_preheat_automation`; new env
  `sauna-preheat-automatic` = false (decides and logs only); calls energy-service. V6 rehearsed on an SSL PostgreSQL
  (0.5.0 applied V1-V5, the new build V6 as a non-owner over TLSv1.3, a second start migrated nothing). Image digest
  `sha256:8dec9417...`; the pod started cleanly, V6 applied, `preheat.automation` read `enabled: true, automatic: false`).
- **0.7.0** (2026-12-12, HAS-605: the entrance door sensor - `GET /home/sauna/events/gen1`, V7 `sauna_door_event`,
  `door` in `GET /home/sauna`, the end of a session by the silence of the door; new property
  `sauna.session.door-silent` (45m), no new env or secret. V7 rehearsed on an SSL PostgreSQL (0.6.0 applied V1-V6, the
  new build V7 as a non-owner, the door read back after a restart). The first Sonar run failed on a 429 of Maven
  Central, its rerun passed. Image digest `sha256:66e96421...`; the pod started cleanly, V7 applied; the actions of the
  sensor set by the shelly-manager session, the first real close at 16:17:44 and open at 16:28:53).
- **0.8.0** (2026-12-14, HAS-602: the forecast of "ready at" - `session.readyForecastAt` in `GET /home/sauna`; no
  migration, no new property, env or secret. Image digest `sha256:e1cb1b88...`; the pod started cleanly, the sessions
  read back "none open", the cabin read 0.88 C and the plug on at 3.2 W after the start; the forecast itself waits for
  the next real session).
- **0.9.0** (2026-12-14, HAS-606: the lights of the sauna follow the cabin through light-service; new env
  `sauna-lights-automatic` = true, properties `sauna.lights.*`, `internal.service.light`; no migration, no secret. The
  eight cloud scenes disabled by the shelly-manager session at 16:31 UTC, read back disabled. Image digest
  `sha256:7428134b...`; the pod started cleanly, the cabin read -0.62 C, no session open - the lights wait for the
  next real session).
- **0.9.1** (2026-12-14, HAS-606, after the first real session with the lights: the colours lagged 30-60 s and skipped
  bands. The probe read every 5 s, every reading to the lights at once past a hysteresis of 0.5 C, 41 hues every 1 C
  from 40 to 80 C, white 255/255/255; an end by the door switches no light off; no migration, no new env or secret.
  Image digest `sha256:03064b51...`; the pod started cleanly, the probe read every ~5 s).
- **0.9.2** (2026-12-21, HAS-613: Spring Boot 4.2.1, the comments and docs of the preheat no longer assume the camera
  on the plug - no change of behaviour, no migration, no new env or secret. On 2026-12-20, before the release, the
  manifest alone set `sauna-preheat-automatic` true, so the preheat follows the session. Before it the plug was read at a steady 3.1 W with the camera until 2026-12-19, 0 W on and idle after the
  move, 1850-1940 W with the fan heater 18:57-19:19; the guard cut that heater twice, switched on in the Shelly app.
  The flag rolled out on the 0.9.1 image (`sha256:03064b51...`); 0.9.2 image digest `sha256:9ee1e537...`, the pod
  started cleanly, the probe and the plug read, `preheat.automation` `enabled: true, automatic: true`. The first real
  session with the automation is left to observation).
- **0.10.0** (2026-12-21, HAS-603: the vestibule thermometer - `vestibule` in `GET /home/sauna`, V8
  `vestibule_temperature`, `GET /home/sauna/vestibule/temperature/history`; new env `sauna-vestibule-gateway-address`
  and `sauna-vestibule-sensor`, no secret. The BLU H&T adopted on SANCTUM BOOK the same day (registry 165). V8
  rehearsed on an SSL PostgreSQL (0.9.2 applied V1-V7, the new build V8). One Sonar issue (S1845, a constant named
  like a method) fixed on the PR. Image digest `sha256:d7386714...`; the pod started cleanly, V8 applied, the reading
  9.8 C heard at 11:25:32 matched the gateway, the first history row stored; the dashboard 0.82.0 shows it).
