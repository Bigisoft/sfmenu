# sfmenu - compact top menu sliders

**Made for Jolla phones running Sailfish OS.** Tested on the Jolla Phone (2026) with Sailfish OS 5.2.

## What it does for you

The sliders in the Sailfish OS top menu (pull down from the top edge) each take a full row with a title and a number above them, so a few of them fill half the screen. sfmenu replaces them with **slim rounded bars, like on Android**:

- the icon sits inside the bar and the filled part shows the level;
- the percentage appears while you drag;
- tap anywhere on a bar to jump to that level, or slide sideways to adjust; swiping up or down on a bar still scrolls the menu;
- press and hold a bar to open its settings, as before.

It covers **screen brightness**, **media volume**, **ringtone volume** (it plays the ringtone while you drag, and 0 switches to silent) and, if you use [sftorch](https://github.com/Bigisoft/sftorch), **flashlight brightness**.

It also adds an **alarm volume** bar. The alarm has its own volume, separate from the ringtone, which Sailfish OS keeps at 100% with no setting for it. The alarm still fades in from silence up to your level, and the bar does not go below 10%, so an alarm can never be silent by mistake.

Which bars show, and in which order, is still up to you in **Settings > Top menu**, like any top menu item.

## Screenshot

<img src="docs/bars.jpg" width="420" alt="The five compact bars: screen brightness, flashlight, media volume (muted), ringtone volume and alarm volume">

From the top: screen brightness, flashlight, media volume (at 0, so the speaker is crossed out), ringtone volume and alarm volume.

## Install

1. On your Jolla phone, allow apps from outside the Jolla Store: **Settings > Security > Untrusted software** and turn it on.
2. Download the latest **sfmenu-...noarch.rpm** from the [Releases page](https://github.com/Bigisoft/sfmenu/releases/latest) on the phone.
3. Tap the downloaded file and confirm **Install**.
4. The home screen loads the new bars when it starts: restart the phone (or the home screen).

**OS updates** may put back the original settings files; the package notices and points them at the bars again by itself. Restart the phone once after the update (it asks you to anyway).

## How it works (technical)

- Every top menu slider is a `jolla-settings` entry of type `list` whose `params.source` names the QML file the top menu loads (`/usr/share/jolla-settings/entries/{sounds,brightness,sftorch}.json`). `sfmenu-apply apply` swaps only those path strings to the bars in `/usr/share/sfmenu`, matching each quoted path exactly once and leaving a changed file alone; `restore` swaps them back. Jolla's top menu code keeps doing everything else (editing mode, reordering, removing).
- The bars are `SettingsControl`s (so press and hold opens the entry's menu) built on one `CompactBar.qml`. They use the same back ends as Jolla's sliders: `DisplaySettings.brightness`, lipstick's `VolumeControl` (a drag stops at the hearing safety limit while it is in force), `ProfileControl.ringerVolume` and the silent profile, profiled's `clock.alert.volume` over D-Bus, and the sftorch service's `SetBrightness`.
- The alarm entry is `sfmenu.json` (`system_settings/look_and_feel/topmenu/sfmenu/alarm_volume`). On first install a oneshot job (`/usr/lib/oneshot.d/sfmenu-topmenu`, run as the user with `add-oneshot --all-users --now`) adds it to `/desktop/lipstick-jolla-home/topmenu_shortcuts` right after the ringtone volume; removal takes it out again.
- The package (`rpm/sfmenu.spec`, built by GitHub Actions in `.github/workflows/rpm.yml`) re-applies the swap through triggers on `jolla-settings-system`, `jolla-settings-system-brightness` and `sftorch`, which fire after our install and after every update of those packages. The scriptlets never restart the home screen.

## Uninstall

In the Terminal: `devel-su pkcon remove sfmenu`. The original sliders come back at the next start of the home screen, and the alarm bar leaves the top menu (the alarm keeps the volume you set; set it to 100% first to go back to the stock level).

## License

MIT, see [LICENSE](LICENSE). Not affiliated with Jolla.
