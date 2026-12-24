# smart-home-sdk

The library and its release history, moved out of `organization.md` (2026-11-26). What crosses into every consumer
stays in `organization.md` ("Shared libraries"); its own `CLAUDE.md` and README go deeper.

## Purpose

Shared domain / API models (household, device registry, calendar, device events, waste collections)

## Consumers

aircon, amx, appliance, blinds, boiler, database, energy, gate, heating, light, media, notification, presence, safety, sauna, shelly-cloud, water, weather

## Releases

- **1.33.0** (HAS-635: the household events of the rain - `rain started`, `rain over` and `room opening open rain` - and the optional `HouseholdNotification.rainfall` (mm, 0-1000) and `openingsKnown` (no default), epic HAS-630; all closed is `openingsKnown` true without `devices`, since an empty list is left out of the JSON; notification-service (HAS-636) reads them before weather-service publishes them (HAS-638, HAS-639); PR #43, released 2026-12-24, on GitHub Packages)
- 1.32.0 (HAS-623: the waste collection models - `WasteFraction` (mixed, selective, bio, bulky, textiles, christmas trees), the written day `WasteCollectionEntry` (`date`, `fractions` 1-6) and the served day `WasteCollection` with the optional server marks `putOutAt`, `putOutBy`, `advanceRemindedAt`, `eveningRemindedAt`, epic HAS-622; new types only, no consumer moves; database-service (HAS-624, HAS-625), notification-service (HAS-626) and the dashboard (HAS-627) take it with their tasks; PR #42, released 2026-12-22, on GitHub Packages)
- 1.31.0 (HAS-589: the household events of the sauna - `sauna started`, `sauna ready` and `sauna heating stalled`, information of sauna-service told once a session, epic HAS-588; no new field (`subject` `Sauna`, `deviceId` the probe of the cabin, still required by the owner 2026-12-09, `room` `sauna`, `temperature` the cabin); the upper bound of `temperature` widened from 60 to 150; notification-service (HAS-590) reads them before sauna-service publishes them; released 2026-12-09, on GitHub Packages)
- 1.30.0 (HAS-565: the household event of a load cut after its work - `load shedding device cut`, epic HAS-520; no new field (`subject` the SOLAX, `devices`, `reminder` 0); the repository LF since (`.gitattributes`, formatter and import sorter `lineEnding` LF); notification-service (HAS-566) reads it before energy-service publishes it (HAS-567))
- 1.29.0 (HAS-550: the household events of the driveway gate left open - `driveway gate open long` (the one alarm, whoever is or is not at home) and `driveway gate closed` (its end, `reminder` 0), epic HAS-548; no new field; the description of `openingSensors` no longer calls the gate without sensors the driveway gate - gate-service decides which gate it is; notification-service (HAS-551) reads them before gate-service publishes them (HAS-552..554))
- 1.28.0 (HAS-545: the household events of a room opening left open in the cold - `room opening open cold` (an alarm) and `room opening closed` (its end, `reminder` 0), epic HAS-543; no new field; notification-service (HAS-546) reads them before heating-service publishes them (HAS-547))
- 1.27.0 (HAS-521: the household events of load shedding - `load shedding started`, `load shedding device running`, `load shedding over` - and the optional `HouseholdNotification.devices`, epic HAS-520; notification-service (HAS-522) reads them before energy-service publishes them)
- 1.26.0 (HAS-509: `MemberPermission.amplifier_unlock` - the button of media-service that unhangs the amplifier after a loss of the grid, epic HAS-508; database, presence, appliance, gate and the dashboard read it before it is granted to anybody)
- 1.25.0 (HAS-480: `GateOpenSource.panel` - the entrance panel at the door as a third way to open the driveway gate, epic HAS-479; `fromValue` throws on a value it does not know, so notification-service (HAS-481) reads it before gate-service publishes it (HAS-483)
- 1.24.0, HAS-456: `DeviceKind` smoke detector / co detector / heat detector at once, `SmartVendor.xsense` with `XsenseBinding` (the serial of the base station, the id it gives a detector), `HouseholdEvent` fire alarm / fire alarm over and the optional `HouseholdNotification.room` - database-service (HAS-457) and the dashboard (HAS-458) move first, notification-service (HAS-462) reads the events before safety-service publishes (HAS-461)
- 1.23.0, HAS-470: `HouseholdEvent` garage gate open cold / open empty house / open long / closed, the optional `HouseholdNotification.openSince` / `temperature`, `openingSensors` allowed for a `gate` - notification-service (HAS-472) reads the events before gate-service publishes them (HAS-475), database-service (HAS-471) and the dashboard accept the sensors of a gate before one is stored
- 1.22.0, HAS-445: `DeviceKind.intercom` / `gate`, `HikvisionBinding` (address, serial number), `SmartVendor.hikvision`, `HouseholdEvent` doorbell ringing / gate opened and the optional `HouseholdNotification.source` (`GateOpenSource`: screen, dashboard) - database-service and the dashboard move first, notification-service (HAS-451) reads the events before gate-service publishes
- 1.21.0, HAS-429: `HouseholdEvent` smog warning / smog over and the optional `HouseholdNotification.pm10` / `pm25` - weather-service publishes, notification-service (HAS-430) must read them first
- 1.20.0, HAS-424: `DeviceKind.air quality sensor`, `BleboxBinding` (address, deviceId), `SmartVendor.blebox` - database-service and the dashboard move first
- 1.19.0, HAS-414: `MemberRequest` gains three optional server marks - `remindedAt`, `doneAnnouncedAt`, `staleAnnouncedAt` - for the evening reminders of notification-service and what the author of a request was told, database-service moves first
- 1.18.0, HAS-377: `DeviceKind.air conditioner`, `GreeBinding` (address, MAC), `SmartVendor.gree` - database-service and the dashboard move first
- 1.17.0, HAS-408: `MemberRequest`, the errand of one member for another - a model of its own, never a field of `HouseholdMember`
- 1.16.0, HAS-311: `DeviceKind.water valve`
- 1.15.0, HAS-326: `DeviceKind.inverter`, `InverterBinding`, `InverterBrand`
- 1.14.0, HAS-347: `HouseholdNotification.member`
- 1.13.0, HAS-271: `DeviceKind.appliance` with `ApplianceSettings`, `HouseholdNotification`, `PushSubscription`)
