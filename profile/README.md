## Smart Home Automation System

It's a microservice application that controls a smart home.

Spring Boot microservices are using

![Java](https://img.shields.io/badge/java-21-yellow?style=plastic)
![SpringBoot](https://img.shields.io/badge/SpringBoot-4.1.1-blue?style=plastic)

SpringBoot services are communicating with home system automations like:

- AMX control system – 2way communication with devices connected to AMX
    - Eaton wireless devices
        - temperature sensors
- Shelly Wi-Fi devices by REST API

## Microservices

- __[amx-service](https://github.com/smart-home-automation-system/amx-service)__ (local-port - `6001`)

  [![CI](https://github.com/smart-home-automation-system/amx-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/amx-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_amx-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_amx-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/amx-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/amx-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/amx-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/amx-service?style=plastic)

- __[heating-service](https://github.com/smart-home-automation-system/heating-service)__ (local-port - `6002`)

  [![CI](https://github.com/smart-home-automation-system/heating-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/heating-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_heating-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_heating-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/heating-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/heating-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/heating-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/heating-service?style=plastic)

- __[notification-service](https://github.com/smart-home-automation-system/notification-service)__ (local-port - `6003`)

  [![CI](https://github.com/smart-home-automation-system/notification-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/notification-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_notification-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_notification-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/notification-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/notification-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/notification-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/notification-service?style=plastic)

- __[ai-service](https://github.com/smart-home-automation-system/ai-service)__ (local-port - `6004`)

  [![CI](https://github.com/smart-home-automation-system/ai-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/ai-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_ai-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_ai-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/ai-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/ai-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/ai-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/ai-service?style=plastic)

- __[database-service](https://github.com/smart-home-automation-system/database-service)__ (local-port - `6005`)

  [![CI](https://github.com/smart-home-automation-system/database-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/database-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_database-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_database-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/database-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/database-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/database-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/database-service?style=plastic)

- __[water-service](https://github.com/smart-home-automation-system/water-service)__ (local-port - `6006`)

  [![CI](https://github.com/smart-home-automation-system/water-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/water-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_water-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_water-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/water-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/water-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/water-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/water-service?style=plastic)

- __[boiler-service](https://github.com/smart-home-automation-system/boiler-service)__ (local-port - `6007`)

  [![CI](https://github.com/smart-home-automation-system/boiler-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/boiler-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_boiler-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_boiler-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/boiler-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/boiler-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/boiler-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/boiler-service?style=plastic)

- __[shelly-cloud-service](https://github.com/smart-home-automation-system/shelly-cloud-service)__ (local-port - `6008`) — work in progress, no endpoints yet

  [![CI](https://github.com/smart-home-automation-system/shelly-cloud-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/shelly-cloud-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_shelly-cloud-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_shelly-cloud-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/shelly-cloud-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/shelly-cloud-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/shelly-cloud-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/shelly-cloud-service?style=plastic)

- __[presence-service](https://github.com/smart-home-automation-system/presence-service)__ (local-port - `6009`) — tracks which household members are at home, from the Wi-Fi clients seen by the UniFi gateway

  [![CI](https://github.com/smart-home-automation-system/presence-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/presence-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_presence-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_presence-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/presence-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/presence-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/presence-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/presence-service?style=plastic)

- __[weather-service](https://github.com/smart-home-automation-system/weather-service)__ (local-port - `6010`) — the weather station of the house: its readings, kept and served (skeleton)

  [![CI](https://github.com/smart-home-automation-system/weather-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/weather-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_weather-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_weather-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/weather-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/weather-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/weather-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/weather-service?style=plastic)

- __[blinds-service](https://github.com/smart-home-automation-system/blinds-service)__ (local-port - `6011`) — the roller shutters: control, the real state and weather-aware schedules (skeleton)

  [![CI](https://github.com/smart-home-automation-system/blinds-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/blinds-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_blinds-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_blinds-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/blinds-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/blinds-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/blinds-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/blinds-service?style=plastic)

- __[light-service](https://github.com/smart-home-automation-system/light-service)__ (local-port - `6012`) — the lights: control, the real state and presence-driven automation (skeleton)

  [![CI](https://github.com/smart-home-automation-system/light-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/light-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_light-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_light-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/light-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/light-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/light-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/light-service?style=plastic)
- __[appliance-service](https://github.com/smart-home-automation-system/appliance-service)__ (local-port - `6013`) — appliance monitoring: the cycles of the washing machine, the dryer and the dishwasher from the power draw of their Shelly plugs, the household told when one finished

  [![CI](https://github.com/smart-home-automation-system/appliance-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/appliance-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_appliance-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_appliance-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/appliance-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/appliance-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/appliance-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/appliance-service?style=plastic)
- __[energy-service](https://github.com/smart-home-automation-system/energy-service)__ (local-port - `6014`) — the energy of the house: the grid meter, the SOLAX and SOFAR inverters, the battery, the balance of the grid (skeleton)

  [![CI](https://github.com/smart-home-automation-system/energy-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/energy-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_energy-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_energy-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/energy-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/energy-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/energy-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/energy-service?style=plastic)
- __[aircon-service](https://github.com/smart-home-automation-system/aircon-service)__ (local-port - `6015`) — the air conditioners of the house: five Gree units over their local protocol (skeleton and driver)

  [![CI](https://github.com/smart-home-automation-system/aircon-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/aircon-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_aircon-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_aircon-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/aircon-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/aircon-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/aircon-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/aircon-service?style=plastic)

- __[gate-service](https://github.com/smart-home-automation-system/gate-service)__ (local-port - `6016`) — the driveway gate and the intercom: the events of the door station, the command of the gate (scaffold)

  [![CI](https://github.com/smart-home-automation-system/gate-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/gate-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_gate-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_gate-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/gate-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/gate-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/gate-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/gate-service?style=plastic)

- __[safety-service](https://github.com/smart-home-automation-system/safety-service)__ (local-port - `6017`) — the fire detectors: the X-Sense smoke detectors and their state from the MQTT of their base station

  [![CI](https://github.com/smart-home-automation-system/safety-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/safety-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_safety-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_safety-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/safety-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/safety-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/safety-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/safety-service?style=plastic)

- __[media-service](https://github.com/smart-home-automation-system/media-service)__ (local-port - `6018`) — the audio and video equipment of the house: the unlock of the amplifier after a loss of the grid

  [![CI](https://github.com/smart-home-automation-system/media-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/media-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_media-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_media-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/media-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/media-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/media-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/media-service?style=plastic)

- __[sauna-service](https://github.com/smart-home-automation-system/sauna-service)__ (local-port - `6019`) — the wood-fired sauna: its cabin temperature, its sessions, the household told when it is ready, the preheat of the vestibule and its lights

  [![CI](https://github.com/smart-home-automation-system/sauna-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/sauna-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_sauna-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_sauna-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/sauna-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/sauna-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/sauna-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/sauna-service?style=plastic)

- __[api-gateway-service](https://github.com/smart-home-automation-system/api-gateway-service)__ (local-port - `6200`) — the only entry point into the cluster

  [![CI](https://github.com/smart-home-automation-system/api-gateway-service/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/api-gateway-service/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_api-gateway-service&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_api-gateway-service)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/api-gateway-service?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/api-gateway-service?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/api-gateway-service?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/api-gateway-service?style=plastic)

## Frontend

- __[web-application](https://github.com/smart-home-automation-system/web-application)__ (local-port - `4200`) — the dashboard of the house: an Angular application for the desktop and, installed on the home screen, for the phones of the household; it talks only to `api-gateway-service`

  [![CI](https://github.com/smart-home-automation-system/web-application/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/web-application/actions/workflows/CI.yml)
  [![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=smart-home-automation-system_web-application&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=smart-home-automation-system_web-application)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/web-application?style=plastic)
  ![GitHub last commit](https://img.shields.io/github/last-commit/smart-home-automation-system/web-application?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/web-application?style=plastic)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/web-application?style=plastic)

## Libraries

- __[shelly-client](https://github.com/smart-home-automation-system/shelly-client)__

  [![CI](https://github.com/smart-home-automation-system/shelly-client/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/shelly-client/actions/workflows/CI.yml)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/shelly-client?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/shelly-client?style=plastic)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/shelly-client?style=plastic)

- __[smart-home-sdk](https://github.com/smart-home-automation-system/smart-home-sdk)__

  [![CI](https://github.com/smart-home-automation-system/smart-home-sdk/actions/workflows/CI.yml/badge.svg)](https://github.com/smart-home-automation-system/smart-home-sdk/actions/workflows/CI.yml)
  ![GitHub Release](https://img.shields.io/github/v/release/smart-home-automation-system/smart-home-sdk?style=plastic)
  ![GitHub Release Date - Published_At](https://img.shields.io/github/release-date/smart-home-automation-system/smart-home-sdk?style=plastic)
  ![GitHub top language](https://img.shields.io/github/languages/top/smart-home-automation-system/smart-home-sdk?style=plastic)
