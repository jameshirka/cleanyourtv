# Sony BRAVIA 4K VH22: cleaned and re-homed

Android 12 (Google TV), build `BRAVIA_VH22_M_PA` STT2.230505.001.S136. Network: built-in Ethernet.
Everything was **disabled**, never uninstalled, with `pm disable-user --user 0`. Run all commands from the
repo root with `TV_HOST=<tv ip>` (the TV needs ADB switched on again first; see "Reconnecting").

## What changed

| Batch (list in `mytv/lists/`) | Disabled |
|---|---|
| `b1-telemetry.txt` | Samba TV viewing tracker (`tv.samba.ssm`, `tv.samba.ssm.ui`), Sony IDD agent, `usercontext`, Qterics agent, `da.service`, Google feedback |
| `b2-ads-demo.txt` | Sony Select, Sony promos, Sony Tab, three demo-mode packages |
| `b3-apps.txt` | YouTube Kids, YouTube Music, Apple TV, Crunchyroll, Kayo, Optus Sport, Paramount+, Sony Pictures Core, Google TV movies |
| `b4-stock-launcher.txt` | Google TV launcher (`launcherx`) and setup wizard (`setupwraith`), replaced by `com.gathin.tvhome` |
| `b5-extras.txt` | Sony LivingFit, Eco Dashboard, Sony Music and Video players |

Already disabled at the factory and left that way: `com.sony.dtv.kenhchonloc`, `com.sony.dtv.b2b.softap`.
Kept on purpose: Netflix, YouTube, Prime Video, Disney+, Plex, SBS, Stan, ABC iview, 9Now, 10, 7plus,
voice assistant, Chromecast built-in, AirPlay/HomeKit, firmware update service, Sony IP control (Home Assistant),
all HDMI/tuner/input services, Play Store and Play Services. Ad-blocking Private DNS was not set (your Pi-hole does that).

Two side effects to know about:
- Disabling the setup wizard deleted the Wi-Fi network saved at first setup. The TV runs on Ethernet. To use Wi-Fi, join it in Settings.
- Held volume moves one step per press. That comes from your QuickBars accessibility app, which filters key events (it was like that before this work).

Backups taken before any change are in `backup/` (package lists, `getprop`, all settings, display values).
Display override `1920x1080` on the 3840x2160 panel was already set and was not touched.

## Re-enable one app

```
TV_HOST=<tv ip> tools/venv/bin/python tools/tv.py 'pm enable com.google.android.youtube.tvkids'
```
Then delete its line from the matching list in `mytv/lists/` so a later restore doesn't expect it off.
Package names are in the lists above. Put the stock Google TV home back first if you ever need it:
`pm enable com.google.android.apps.tv.launcherx` and `pm enable com.google.android.tungsten.setupwraith`.

## Restore everything

`mytv/restore.sh` turns off the key helper, removes the theme, re-enables the stock launcher and wizard, then every batch.
It was written from the recorded state and has not been run on the TV, because that would undo this setup.

## Change the dock order

Edit `mytv/theme/config.json`, key `dock_apps` (a package name per slot; the dock has four slots). Then:
```
TV_HOST=<tv ip> tools/theme.sh mytv/theme
```
Package names: `tools/venv/bin/python tools/tv.py 'pm list packages -3'`. Netflix `com.netflix.ninja`, Prime Video
`com.amazon.amazonvideo.livingroom`, YouTube `com.google.android.youtube.tv`, 10 `au.com.tenplay`, Plex `com.plexapp.android`.
For 5 to 7 slots, set `columns` in the same file (see `themes/README.md`).

## Change the wallpaper

Put a `wallpaper.jpg` (16:9, about 1920x1080) in `mytv/theme/` and run the same `tools/theme.sh mytv/theme` command.
Delete the file and re-run to go back to the plain black look. `tools/theme.sh --reset` removes the theme completely.

## Remote buttons

`HomeKeyService` (accessibility) maps: Settings gear (scancode 646) to Settings, the Bravia Core button (496) and the
Crunchyroll button (507) to Plex. Netflix, YouTube, Prime and Disney+ buttons are routed by Sony's own service.
Edit `app_keys` in `mytv/theme/config.json`; a force-stop of the launcher (`am force-stop com.gathin.tvhome`) switches the helper off.

## Rebuild and reinstall the launcher

```
TV_HOST=<tv ip> mytv/build-and-install.sh
```
Needs JDK 17 (installed at `~/.cache/jdk17`) and Android SDK platform 34. It disables nothing.

## Reconnecting

ADB was switched off when this was finished. To use these scripts again: Settings > Device Preferences > Developer options,
turn on USB debugging and Network debugging, accept the prompt on the TV, then `adb connect <tv ip>:5555`.
Switch them off again afterwards.

## Note on the lists

`mytv/lists/` holds copies of the batch lists. On the Mac where they were applied, `tools/disable.sh` also saved recovery
records in `~/.cleanyourtv/` keyed to the `work/` copies, and `mytv/restore.sh` uses those. On any other computer it
re-enables each package in `mytv/lists/` by name with `pm enable`.
