# sd-levels-app

![Skills app on phone and tablet](docs/preview.png)

A skills and XP system for FiveM with a built-in app for [sd-phone](https://github.com/Samuels-Development/sd-phone) and sd-tablet.

It is [sd-levels](https://github.com/Samuels-Development/sd-levels) by Samuel and the phone app in one resource.

## Install

Needs `ox_lib`, `oxmysql` and QBCore, Qbox or ESX. The app needs `sd-phone`.

1. **Remove `sd-levels`** if you have it. This replaces it, and your saved XP carries over.
2. Drop the folder into `resources` as `sd-levels-app`.
3. Add to `server.cfg`, after your framework, `ox_lib` and `oxmysql`:

```
ensure sd-levels-app
```

Skills are defined in `levels.lua`. The app name and install mode are in `config.lua`.

## Usage

Players check their skills in the Skills app. There is no separate screen or `/levels` command.

Server exports:

```lua
exports['sd-levels-app']:GetPlayerXP(source, 'COOKING')
exports['sd-levels-app']:GetPlayerLevelAndProgress(source, 'COOKING')
exports['sd-levels-app']:SetPlayerXP(source, 'COOKING', 500)
exports['sd-levels-app']:IncreasePlayerXP(source, 'COOKING', 50)
exports['sd-levels-app']:DecreasePlayerXP(source, 'COOKING', 50)
```

Scripts that already call `exports['sd-levels']` keep working.

## Build

The app UI is already built. After changing it:

```
cd ui
npm install
npm run build
```

## License

GPL-3.0, same as sd-levels.
