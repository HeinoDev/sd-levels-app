# sd-levels-app

![Skills app on phone and tablet](docs/preview.png)

Your [sd-levels](https://github.com/Samuels-Development/sd-levels) skills as an app on [sd-phone](https://github.com/Samuels-Development/sd-phone) and sd-tablet. Shows level, XP and progress per skill, updates live, follows light/dark theme.

Built from the Svelte [app template](https://github.com/Samuels-Development/sd-phone-app-templates).

## Install

Needs `ox_lib`, `sd-levels` and `sd-phone`.

1. Drop the folder into `resources` as `sd-levels-app`.
2. Add to `server.cfg`, below `sd-levels` and `sd-phone`:

```
ensure sd-levels-app
```

Name and install mode are in `config.lua`. Skills come from `sd-levels/levels.lua`; restart this resource after editing it.

## Build

The UI is already built. After changing it:

```
cd ui
npm install
npm run build
```
