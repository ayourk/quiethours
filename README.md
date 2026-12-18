# Quiet Hours

Quiet Hours silences a Sailfish OS phone on a weekly schedule and lets it ring again afterward. It is a small native app for Sailfish OS 5.2 and later.

I created this so that my phone stays silent while I'm at work. I work from home and can't have ringtones blaring while I'm receiving incoming calls. I kept forgetting to come back off silent after work and this is the result.

## What it does

- Switches the sound profile to Silent at the time you choose and back to ringing at the end time. Overnight ranges work, for example 22:00 to 07:00.
- Lets you choose the days quiet hours start on.
- Shows the sound profile right now. "Ring now" and "Silence now" in the pull-down menu, and the button on the app's cover, switch it by hand until the next scheduled change.
- "Test ring and vibrate" plays what an incoming call would do right now with the current profile, for 6 seconds: the ringtone if ringing is on, vibration if vibration is on. Tap it again to stop early.
- The changes happen on time even while the phone sleeps: they are system timed events, which wake the phone. They survive a restart.
- Optional, and off unless you turn it on: **emergency alerts follow Silent.** While the phone is on Silent, emergency alerts (cell broadcast) still show their message and vibrate, but play no tone. On Sailfish OS 5.3 and later, alerts the phone marks as critical always sound. Turn this on only if you accept the risk of missing an alert.

Nothing is set after installing: quiet hours are off and there is no schedule. Open the app, turn "Quiet hours" on, and choose both times and at least one day.

## Install

As root on the phone (`devel-su`):

```
curl -fsSLo /tmp/ayourk-sailfish.key https://jolla.cabrage.net/rpm-gpg-ayourk-sailfish.key
rpm --import /tmp/ayourk-sailfish.key
ssu ar ayourk-apps https://jolla.cabrage.net/apps/
pkcon refresh
pkcon install quiethours
```

Or download the package from https://jolla.cabrage.net/apps/ and install it with `rpm -Uvh`.

The package starts the settings watcher in the running session, so the app works right after installing.

## Remove

As root: `pkcon remove quiethours`. The scheduled events stay until the next run of the schedule. To clear them right away, turn quiet hours off in the app before removing it.

## How it works

- The app runs sandboxed (Sailjail). It can reach only its own settings and the sound profile service: `/etc/sailjail/permissions/quiethours.profile` adds that one service to the base sandbox.
- Settings are kept in dconf under `/apps/quiethours/`. Outside the sandbox, `quiethours-settings.path` (a systemd user unit) notices when settings change and starts `quiet-hours changed`, which acts only when Quiet Hours' own settings differ from the ones last scheduled. It replaces the app's timed events and sets the right profile at once. `quiethours-schedule.service` does the same at every login. `quiet-hours status` shows the current state.
- The emergency alert option works through ngfd, the phone's feedback service. The package links `/usr/share/ngfd/events.d/quiethours-cellbroadcast.ini` to `~/.local/state/quiethours/quiethours-cellbroadcast.ini`. That file exists only while the option is on, and ngfd ignores the link when it is missing. No Jolla file is changed.
- It is not in the Jolla Store: the Store does not accept background services, extra sandbox rules or files outside the app's own folder.

## Building from source

The package is noarch (QML and a shell script, nothing to compile), so any machine with `rpmbuild` can build it; the Sailfish SDK and the SailfishOS:Chum build service use the same spec.

```
git archive --format=tar.gz --prefix=quiethours-0.1.2/ -o ~/rpmbuild/SOURCES/quiethours-0.1.2.tar.gz HEAD
rpmbuild -bb rpm/quiethours.spec
```

Then install the result on the phone with `rpm -Uvh` as root. Keep the version in the archive name and prefix the same as `Version:` in `rpm/quiethours.spec`.

Layout:

| Path | What it is |
|---|---|
| `qml/` | the app (run by `sailfish-qml quiethours`) |
| `libexec/quiet-hours` | the backend: `apply`, `schedule`, `changed`, `status` |
| `systemd/` | user units: schedule at login, watch the settings |
| `sailjail/quiethours.profile` | the one rule added to the app's sandbox |
| `ngfd/` | the optional emergency alert rule |
| `icons/` | launcher icon (SVG and the PNG sizes Sailfish uses) |
| `rpm/quiethours.spec` | package recipe, with SailfishOS:Chum metadata |

## Problems and suggestions

Open an issue at https://github.com/ayourk/quiethours/issues. Please include your Sailfish OS version and the output of `/usr/libexec/quiethours/quiet-hours status`, run as the normal user.

## License

GPL-3.0-only. Source: https://github.com/ayourk/quiethours (also next to the package at https://jolla.cabrage.net/src/).
