# media-service

What this service does and its release history - the detail a task on this service, or on a service that talks to it,
reads first. Its own `CLAUDE.md` and README go deeper. Local port 6018.

## Depends on - read also

- Calls over HTTP: `database-service` (`GET /home/household/profiles`, the member who presses) and the amplifier on the
  LAN (`deployment-tools/scripts/media/amplifier.md`).
- Called by: `api-gateway-service` (`/media`, `/media/**`, every method - gateway 0.14.0, HAS-516) and through it the
  dashboard - its media page `/media` since web-application 0.63.0 (HAS-517), since 0.63.1 for the administrator and a
  member with `amplifier_unlock`.
- Calls the LG webOS television of the bedroom over SSAP (`wss://<address>:3001/`,
  `deployment-tools/scripts/media/lg-tv.md`) - from 0.4.0; the Samsung television of sanctum over HTTP
  (`GET http://<address>:8001/api/v2/`, `deployment-tools/scripts/media/samsung-monitor.md`) - from 0.5.0.
- Calls `amx-service` (`POST /home/amx/television/wake`, k8s DNS, `internal.service.amx`) for the wake of the LG - from
  0.7.0, needs amx-service >= 2.9.0 and `Gateway_SpringBoot_REST_nl3_1_0` on the Television master.
- Reads the Shelly plug of the treadmill (TREADMILL, Plug S Gen3, `Switch.GetStatus` through `shelly-client` 2.7.0,
  `treadmill-address` of the manifest) - from 0.8.0; **switches its relay off** (`Switch.Set`) from 0.11.0 - the plug is
  also the BTHome gateway of the weather station and of the bedroom sensors, which keeps working with the relay off.
- Calls the Denon AV receiver over telnet (port 23, `deployment-tools/scripts/media/denon-amplifier.md`) - from 0.13.0
  (HAS-579).
- Broker: none. Database: `home-automation-media` (since 0.6.0, HAS-534), pool 2, Flyway (`flyway-url-media` of the
  secret `database`).
- **Before a change that touches what crosses these lines, read their files too**: `database-service.md`,
  `api-gateway-service.md`, `amx-service.md`, `web-application.md` - and the contracts in `../organization.md`.

## What it does

The audio and video equipment of the house (owner, 2026-11-24). Its first job is the unlock of the amplifier (epic
HAS-508): the Harman Kardon amplifier hangs after every loss of the grid and works again once any file is sent to the
firmware form of its web page; a member with `amplifier_unlock` presses a button in the dashboard. Its state cannot be
read - never design a status or a detection, and the unlock is a button only, never automatic (owner, 2026-11-24; the
rules are in the `CLAUDE.md` of the repository since HAS-515).

Since HAS-515 the unlock: `POST /home/media/amplifier/unlock?source=dashboard&member=` sends one `POST
/goform/formPostHandler` (multipart, the file `appFirmware` of a few bytes and `appFirmwareFile=Upload`); a 302 to
`.../bl_bcd_error.asp` or to the start page `/1000/` is the success (202) - since 0.3.1: the first real unlock, after
the grid outage of 2026-11-30, was answered with `/1000/` and the amplifier worked again while 0.3.0 answered 502. Sent once, never retried, one at a time (409 `UNLOCK_IN_PROGRESS`); the
member checked against the profiles (400 `UNKNOWN_MEMBER`, 503 `REGISTRY_UNAVAILABLE`) - since 0.3.0 no role or
permission is judged (owner, 2026-11-27: the dashboard decides who is offered the button; 0.2.0 answered 403
`NOT_PERMITTED`); 502 `AMPLIFIER_REFUSED`, 503 `AMPLIFIER_UNAVAILABLE`, 504 `AMPLIFIER_TIMEOUT`. The address of the
amplifier is `amplifier-address` of the manifest, required. Not routed before HAS-516.

Since HAS-533 (0.4.0, epic HAS-531) the client of the LG television of the bedroom, at the treadmill: `TelevisionReader`
(one reading - `ON` with the input, `OFF`, `FAILED`; the Samsung of HAS-542 implements it next) and `TelevisionClient`,
one short SSAP session per reading - TLS pinned by the SHA-256 of the self-signed certificate, `register` with the client
key (secret `media`, key `television-client-key`), `getPowerState`, while on `getForegroundAppInfo`
(`com.webos.app.hdmi2` is `HDMI_2`). No connection or no answer in time is `OFF` (the television answers nothing in
standby); a television reached that could not be read is `FAILED` (WARN). The upgrade goes without an `Origin` header -
the LG closes the socket on an http(s) Origin, which Netty adds by itself (found by the first real reading). The
televisions are a list, `media.televisions[]`, not the registry; nothing calls the reading yet - the state tracking and
the commands come next. Real readings from a local run on 2026-12-02: `ON` / `HDMI_2` in 618 ms as the screen showed,
`OFF` in standby.

Since HAS-542 (0.5.0) the reader of the Samsung television of sanctum (read only): `SamsungTelevisionReader`, one `GET
/api/v2/` per reading, no pairing and no command; `device.PowerState` `on` is `ON` (no input), `standby` is `OFF`. The
Samsung answers in standby too (HAS-532), so no connection or no answer in time is `FAILED` at INFO - **unlike the LG,
never `OFF`**; an answer that is not the model or a socket closed after connecting is `FAILED` with a WARN. Configured as
`media.televisions[1]` (samsung, sanctum) with the required `television-sanctum-address`; no secret. Real readings from a
local run on 2026-12-02: `OFF` in standby, `ON` with the picture shown (about 0.3 s each).

Since HAS-534 (0.6.0) the state tracking: `TelevisionTracker` reads both televisions every 30 s (inside
`ScheduledPass.bounded`, 25 s; a television timeout must be below it), all at once; `television_state` (one row a
television, `changed_at` moved only on a change) and `television_session` (`started_at`, `last_seen_at`, `ended_at`, one
open session a television). On starts or continues a session, off ends it, a gap above 5 minutes ends it at its last
sight; a `FAILED` reading changes nothing. The database is the state, so the Deployment is `Recreate`. Verified on
2026-12-03 after the deploy: Flyway applied V1 to the empty database, the LG session (09:45 - 09:59) and the Samsung
session (09:44 - 10:21) started and ended as the owner switched them. What the usage reads (HAS-535) must know - a stale
open session of a Samsung without power, one LG timeout splitting a session, the change of the clocks - is in the
`CLAUDE.md` of the repository.

Since HAS-537 (0.7.0) the commands of the LG: `POST /home/media/televisions/{id}/power?state=on|off&source=dashboard&member=`
and `.../input?input=` (the name the LG gives, `HDMI_2` the treadmill), 202. The television first (404
`UNKNOWN_TELEVISION`, a command its vendor does not take 409 `TELEVISION_COMMAND_NOT_SUPPORTED` - the input of the
Samsung since HAS-578), then the member as for the unlock, then the command, sent once. On is a wake through amx-service (502
`WAKE_FAILED`), confirmed by the readings of the tracker (`WakeWatch`: an INFO with the seconds, a WARN when still off
2 min after); off and the input over SSAP - 503 `TELEVISION_UNAVAILABLE` when nothing was sent (off on an LG in standby),
502 `TELEVISION_REFUSED`, 504 `TELEVISION_TIMEOUT` once written and unanswered. Verified on 2026-12-03 through the
gateway: on after 3 h 48 min of standby (on 7 s after the wake), `HDMI_2`, off - each 202 within 0.3 s; the LG answers
`turnOff` before it closes the socket; off again 503 after 5 s; the Samsung 409.

Since HAS-578 (0.12.0) the Samsung of sanctum takes the same `.../power?state=on|off` (its input stays 409): one `POST
https://<address>:1516/` of Samsung IP Control (JSON-RPC 2.0 `powerControl`, `powerOn` / `powerOff`, the token of its
pairing of HAS-577 in `params.AccessToken`), sent once, no wake (it answers in standby), TLS pinned by the fingerprint.
Its server reads header names case-sensitively: `Accept: application/json`, `Host` and `Content-Length` exactly -
reactor-netty's `host` and `content-length` are answered 400 with an empty body, so `CapitalisedHeaders` (a Netty
handler) renames them (0.12.1 the length, 0.12.2 the host). A wrong or revoked token is HTTP 200 `-32700` - 502
`TELEVISION_PAIRING_LOST` (pair again, replace the secret); any other answer 502 `TELEVISION_REFUSED`, none in time 504.
Variables `television-sanctum-fingerprint` (plain) and `television-sanctum-token` (secret `media`), both mandatory; the
token masked in the Logbook bodies. Verified on 2026-12-07 on 0.12.2: on (202, the reading `on` 8 s later) and off (202,
`off` at the next reading), the token logged as `XXX`.

Since HAS-579 (0.13.0) the power of the Denon AV receiver: `media.amplifiers[]` (a list, not the registry; the Denon,
id 1, `amplifier-denon-address`, required, plain env), read and switched over its telnet control protocol (port 23, lines
ending in CR; Network Control "Always On", so it answers in standby). `GET /home/media/amplifiers` reads each one when
asked (`id`, `vendor` `denon`, `state` `on` / `off` - left out when not known, never off; nothing stored).
`POST /home/media/amplifiers/{id}/power?state=on|off&source=dashboard&member=` - the amplifier first (404
`UNKNOWN_AMPLIFIER`, new), the member as for the unlock, then `PWON` / `PWSTANDBY`, sent once; 202 once the line of the
state sent came (`PW?` asked after 1 s for a receiver that does not echo a state it is in; the other state on the way is
no answer). 503 `AMPLIFIER_UNAVAILABLE` (not reached, nothing sent), 504 `AMPLIFIER_TIMEOUT` (may have been carried
out), 502 `AMPLIFIER_REFUSED` (closed before the answer) - the codes of `AmplifierError`, shared with the unlock; the
dashboard (HAS-580) words them per button. The Harman Kardon gets no power control (owner, 2026-12-05). Verified on
2026-12-07 after the deploy through the gateway: read `off`, on (202, read `on`) and off (202, read `off`) on the real
receiver.

Since HAS-540 (0.8.0) the treadmill: `TreadmillTracker` reads its plug every 10 s (inside `ScheduledPass.bounded`, 8 s;
a whole Shelly call 2 s + 4 s below it, refused at the start); `TreadmillPlug` keeps the latest reading (answered with
the output, the draw, the energy counter and `working`, or failed) in memory - the bean the television rule of HAS-538
follows. The belt works at a draw of 20 W and above with the relay on; a pause or a gap in the readings up to 3 minutes
does not split a session (the thresholds of HAS-532, owner 2026-12-03), the first reading past it ends the session at
its last sight; the energy is the sum of the steps of `aenergy.total`. `treadmill_session` (Flyway V2, one open session);
a failed reading changes nothing. Since HAS-582 (0.11.1) a failed reading is a WARN only once
`media.treadmill.failures-before-warn` readings in a row failed (3 by default, at least 1 - 30 s without the plug; about
ten single failures a night had each been a WARN): below it DEBUG, above it nothing, the INFO of the return only after
that WARN; a failed database write stays a WARN at the first failure. `GET /home/media/treadmill` (powered, working, power, readAt - only while the latest
reading answered; since, todaySeconds), `/treadmill/sessions?from=&to=` and `/treadmill/days?from=&to=` (dates of the
house, both included, at most 92 days - 400 `INVALID_PERIOD`); a session belongs to the day it started on. Verified on
2026-12-03 after the deploy: Flyway applied V2, the plug read off through the gateway, `INVALID_PERIOD` answered.

Since HAS-538 (0.9.0) the television rule of the treadmill: `TreadmillRule`, a pass every 15 s (inside
`ScheduledPass.bounded`, 12 s; the LG timeout must be below it, refused at the start) on the latest reading of
`TreadmillPlug` - no read of its own, at most one command a pass. The plug switched on (relay off, then on; a first reading
after a start of the pod is none) wakes the LG of `media.treadmill.television` through amx-service, the next passes send
`media.treadmill.input` (`HDMI_2`) for at most 2 minutes (then a WARN); off once the belt has not worked for
`media.treadmill.off-after` (5 min since 0.11.0, 10 min before) without a break, counted from the switch-on too - switching the plug off is no trigger
of its own. A television already on when the treadmill starts is switched and switched off like a woken one; one switched
on by hand without the treadmill is never touched; the Samsung is never part of it (owner, 2026-11-28 and 2026-12-03).
Judged by the time of the readings, so a failed reading holds the rule. A wake and an off are stored before they are sent
(never repeated after a cut pass); the input after its outcome. `treadmill_rule` (Flyway V3, one row: `automation` on by
default, `last_output`, `phase`, `started_at`, `last_working_at`); `GET /home/media/treadmill` answers `rule`
(`automation`, `phase` - idle, waking, switching input, following, input failed - `since`, `offAt`), `PUT
/home/media/treadmill/automation` `{"enabled": bool}` (400 `INVALID_AUTOMATION` without it) - switched off, a rule in
progress ends and the television is left as it is. Resuming the belt after the off with the plug still on does not
wake the television again - only a switch-on of the plug starts the rule. Verified on 2026-12-04 after the deploy: Flyway
applied V3, `rule` read as automation on, phase idle.

Since HAS-584 (0.11.0) the plug of the treadmill goes off after its television (owner, 2026-12-04): the pass after an
off that was carried out - about 15 s later, no second timer, also when the belt never started - sends `Switch.Set`
off, once, never repeated. A television that was off already (503 `TELEVISION_UNAVAILABLE`) counts as switched off; one
that refused the off or did not answer in time (502 / 504) leaves the plug on with a WARN. With the switch of the rule
off nothing is touched; a plug whose switch-on the rule did not follow is never switched off. **Power is never taken
from a working belt** (the owner's rule) - three checks, every doubt leaves the plug on: the latest reading shows the
relay on, not working and a draw below `media.treadmill.standby-power` (8 W; the plug with the belt standing draws
3.8 - 4.6 W, a belt that starts or stops 12 - 55 W); no reading of the tracker saw the belt work within `off-after`; a
read of the rule's own right before the command (cut after 4 s) shows the same. New phase `switching plug off`
(Flyway V4 replaces the CHECK of the phase; `offAt` left out in it); `last_output` false is stored once the plug took
the command, so switching it on again is a switch-on like any other. Left as it is: an LG that is on but does not
answer its registration reads as off already, and then the plug goes off too. Verified on 2026-12-05 after the deploy:
Flyway applied V4, a clean start, the plug read off, `rule` automation on and idle. **The first real session**
(2026-12-05, the owner on the treadmill): the plug switched on 12:49:10, the LG on 9 s after the wake and on HDMI_2
at 12:49:25, the belt at work 12:49:30 - 12:51:24 (session 5, 113 s, 2.5 Wh - stored as before; one failed read of
the plug in between did not split it), the television off at 12:56:42 (5 min 18 s after the last sight of the belt -
one reading and one pass), **the plug off at 12:56:57**, the first `Switch.Set` of the service: the device reads
`output` false with `source` `HTTP_in`, no restart of the plug, its MQTT connected, and its Bluetooth gateway goes on
(the weather station every few seconds, weather-service not silent). No bedroom sensor had an event in the half hour
after it - they had reported through the same gateway with the relay off earlier that day. **The plug switched on
with the belt never started** (the same day): on at 13:42:27, the LG woken and on HDMI_2, no session of the
treadmill, the television off at 13:47:44 (5 min 17 s after the switch-on) and the plug off at 13:47:59 - `output`
false, `source` `HTTP_in`, the weather station still received. Not seen by anybody: the lead of the phase on the
real dashboard (about 15 s).

Since HAS-535 (0.10.0) the usage reads of the televisions, for their cards on the dashboard (HAS-536):
`GET /home/media/televisions` - every television of the list in its order: `id`, `vendor` (`lg` / `samsung`), `room`,
`state` (`on` / `off`), `since`, `checkedAt`, `input`, `todaySeconds`; `state`, `since` and `input` left out before the
first reading and while the latest one is older than 5 minutes (never off); `since` while on is the start of the open
session (a gap starts a new one without a change of the state); `input` only while on, the LG only, from the latest
reading kept in memory. `GET /home/media/televisions/{id}/sessions?from=&to=` (the sessions with time in the period,
`endedAt` left out while one lasts, `seconds` the whole session) and `/days?from=&to=` (`date`, `sessions`, `seconds`, every
day; **a session split at midnight**, unlike the treadmill); 404 `UNKNOWN_TELEVISION` first, 400 `INVALID_PERIOD` (now in
`UsageError`, shared with the treadmill - the code unchanged). The time is computed in SQL: an open session up to its
last sight, lengths taken in the zone of the house (the hour skipped in spring not counted, an autumn session out of
order counted 0). Verified on 2026-12-04 after the deploy through the gateway: both televisions read off, the sessions
of the LG on 2026-12-03 / 04 and of the Samsung on 2026-12-03 as the tracker stored them, the days summed (LG today
1614 s = its two sessions), 404 and 400 answered.

Since HAS-514 a scaffold: Spring Boot 4.2.0, `cholewa-commons` 2.0.0 (the error contract), `smart-home-sdk` 1.29.0 (since 0.4.0);
no broker; stateless until 0.5.0 (`RollingUpdate`), `Recreate` since 0.6.0 with its database. Base path `/home/media`, scraped by
Prometheus under `app="media-service"`.

## Releases

- **0.13.0** (2026-12-07, HAS-579: the power of the Denon - `GET /amplifiers`, `POST /amplifiers/{id}/power`,
  `UNKNOWN_AMPLIFIER`; required plain env `amplifier-denon-address`, no new secret, no migration). Verified after the
  deploy: the image digest of Docker Hub, a clean start, 0 restarts; the Denon switched on and off for real.
- 0.12.2 (2026-12-07, HAS-578: `Host` sent under its exact name too - the first real command of 0.12.1 was answered
  400 for `host`; no endpoint change, no new variable). Verified after the deploy: the image digest of Docker Hub, a clean
  start, 0 restarts; the Samsung switched on and off for real.
- **0.12.1** (2026-12-06, HAS-578: `Content-Length` sent under its exact name - the first real command of 0.12.0 was
  answered 400 for `content-length`). Deployed and verified (digest, a clean start); its real command failed on `host`.
- **0.12.0** (2026-12-06, HAS-578: the power of the Samsung over IP Control, `TELEVISION_PAIRING_LOST`, the variables
  `television-sanctum-fingerprint` and `television-sanctum-token` - a new key in the secret `media`). Deployed and
  verified (digest, a clean start); its real command failed on `content-length`.
- **0.11.1** (2026-12-05, HAS-582: a failed reading of the treadmill plug is a WARN only after
  `media.treadmill.failures-before-warn` (3) failures in a row, below it DEBUG, the return an INFO only after a WARN; no
  endpoint change, no migration, no new variable, no new secret). Verified after the deploy: the image digest of Docker
  Hub, a clean start, 0 restarts.
- 0.11.0 (2026-12-05, HAS-584: the television off after 5 min instead of 10 and the plug of the treadmill switched
  off after it, only while the belt certainly stands - `media.treadmill.standby-power`, the phase `switching plug off`,
  Flyway V4; no endpoint change, no new variable, no new secret)
- 0.10.0 (2026-12-04, HAS-535: the usage reads of the televisions - `GET /televisions`, `/televisions/{id}/sessions`,
  `/televisions/{id}/days`; `INVALID_PERIOD` moved to `UsageError`, the code unchanged; no migration, no new variable,
  no new secret)
- 0.9.0 (2026-12-04, HAS-538: the television rule of the treadmill - the LG on with the plug, `HDMI_2`, off 10 min
  after the belt stopped (Flyway V3), its switch `PUT /treadmill/automation`; no new variable, no new secret)
- 0.8.0 (2026-12-03, HAS-540: the treadmill - its plug read every 10 s, its sessions (Flyway V2), three routed reads;
  required `treadmill-address`, shelly-client 2.7.0; no new secret)
- 0.7.0 (2026-12-03, HAS-537: the commands of the LG - on through the wake of amx-service 2.9.0, off and the input
  over SSAP; no new secret)
- 0.6.0 (2026-12-03, HAS-534: the database `home-automation-media` - Flyway V1, pool 2, required `database-password` -
  and the state tracking of both televisions; the Deployment goes to `Recreate`)
- 0.5.0 (2026-12-02, HAS-542: the reader of the Samsung television over its REST API; `media.televisions[1]` with the
  required `television-sanctum-address`; the release event was lost by GitHub, the image built by `workflow_dispatch`)
- 0.4.0 (2026-12-02, HAS-533: the client of the LG television over SSAP; `media.televisions[]` with the
  required `television-bedroom-address`, `television-bedroom-fingerprint`, `television-client-key`; SDK 1.29.0)
- 0.3.1 (2026-11-30, HAS-515: the redirect to the start page `/1000/` is a success of the unlock too; SDK 1.27.0)
- 0.3.0 (2026-11-27, HAS-517: the member is checked to exist, never for a role or a permission - `NOT_PERMITTED`
  gone)
- 0.2.0 (2026-11-27, HAS-515: the unlock of the amplifier)
- 0.1.0 (2026-11-26, HAS-514: the scaffold - an empty service that answers its probes)
