# sfmenu - compact top menu sliders

**Made for Jolla phones running Sailfish OS.** Tested on the Jolla Phone (2026) with Sailfish OS 5.2.

## What it does for you

The sliders in the Sailfish OS top menu (pull down from the top edge) each take a full row with a title and a number above them, so a few of them fill half the screen. sfmenu replaces them with **slim rounded bars, like on Android**:

- the icon sits inside the bar and the filled part shows the level;
- the percentage appears while you drag;
- tap anywhere on a bar to jump to that level, or slide sideways to adjust; swiping up or down on a bar still scrolls the menu;
- press and hold a bar to open its settings, as before.

It covers **screen brightness**, **media volume**, **ringtone volume** (it plays the ringtone while you drag, and 0 switches to silent) and two bars that only show while they are useful:

- **Flashlight brightness**, if you use [sftorch](https://github.com/Bigisoft/sftorch): shown only while the light is on. Slide it down to 0% to turn the light off; it comes back at the brightness it had before.
- **Music during call**, if you use [sfeq](https://github.com/Bigisoft/sfeq) (Equalizer): shown only during an app call (Discord, Teams and others). In an app call the volume keys set the voices; this bar sets the music, from silent up to its normal volume.

It also adds an **alarm volume** slider to **Settings > Sounds and feedback**, right under the media volume. The alarm has its own volume, separate from the ringtone, which Sailfish OS keeps at 100% with no setting for it. The alarm still fades in from silence up to your level, and the slider does not go below 10%, so an alarm can never be silent by mistake.

Which bars show, and in which order, is still up to you in **Settings > Top menu**, like any top menu item.

## Screenshot

<img src="docs/bars.jpg" width="420" alt="Compact bars: screen brightness, flashlight, media volume (muted), ringtone volume and an older alarm volume bar">

From the top: screen brightness, flashlight, media volume (at 0, so the speaker is crossed out) and ringtone volume. The alarm volume bar at the bottom is from version 1.1; the alarm volume is now in Settings > Sounds and feedback.

## Install

1. On your Jolla phone, allow apps from outside the Jolla Store: **Settings > Security > Untrusted software** and turn it on.
2. Download the latest **sfmenu-...noarch.rpm** from the [Releases page](https://github.com/Bigisoft/sfmenu/releases/latest) on the phone.
3. Tap the downloaded file and confirm **Install**.
4. The home screen loads the new bars when it starts: restart the phone (or the home screen).

**OS updates** may put back the original settings files; the package notices and points them at the bars again by itself. Restart the phone once after the update (it asks you to anyway).

## How it works (technical)

- Every top menu slider is a `jolla-settings` entry of type `list` whose `params.source` names the QML file the top menu loads (`/usr/share/jolla-settings/entries/{sounds,brightness,sftorch,sfeq}.json`). `sfmenu-apply apply` swaps only those path strings to the bars in `/usr/share/sfmenu`, matching each quoted path exactly once and leaving a changed file alone; `restore` swaps them back. Jolla's top menu code keeps doing everything else (editing mode, reordering, removing).
- The bars are `SettingsControl`s (so press and hold opens the entry's menu) built on one `CompactBar.qml`. They use the same back ends as Jolla's sliders: `DisplaySettings.brightness`, lipstick's `VolumeControl` (a drag stops at the hearing safety limit while it is in force), `ProfileControl.ringerVolume` and the silent profile, the sftorch service (`State`, `SetBrightness`, `Toggle`) and the sfeq service (`State`, `SetCallMusic`).
- **Bars that hide**: the flashlight and call music bars never set `visible: false` and never leave the menu: they fold to zero height and opacity (`contentHeight`, `opacity`, `enabled`), so the menu's grid keeps the same items. They ask their service only while the top menu is open (`Lipstick.compositor.topMenuLayer.active`), every 0.7 s and 2 s, and send values while dragging at most every 120 ms.
- **Alarm volume**: `sfmenu-apply` also points the Sounds page entry (`sounds.json`, `SoundsPage.qml`) at `/usr/share/sfmenu/SoundsPage.qml`, a wrapper that loads Jolla's own page from its own file and inserts `AlarmVolumeSlider.qml` (profiled's `clock.alert.volume` over D-Bus, with the page's `SliderValueLabel` style) after the last slider of the column that holds the page header. If that column is not found the page shows unchanged. Versions before 1.2 had an alarm bar in the top menu; `/usr/lib/oneshot.d/sfmenu-topmenu` (run as the user with `add-oneshot --all-users --now`) takes it out of `/desktop/lipstick-jolla-home/topmenu_shortcuts`.
- The package (`rpm/sfmenu.spec`, built by GitHub Actions in `.github/workflows/rpm.yml`) re-applies the swap through triggers on `jolla-settings-system`, `jolla-settings-system-brightness`, `sftorch` and `sfeq`, which fire after our install and after every update of those packages. The scriptlets never restart the home screen.

## Update notices

Once a day the phone asks GitHub whether a newer version of this add-on is out. If there is one, you get a notification; tap it to open the download page, then install the new RPM as before. Nothing is downloaded or installed on its own, and the notice goes away once the update is installed. Turn it off in a terminal on the phone with `dconf write /apps/sfupdate/enabled false` (this turns it off for all add-ons from the same author; `dconf reset /apps/sfupdate/enabled` turns it back on).

Technical: the user timer `sfmenu-update.timer` (enabled for all users with `systemctl --global enable`, runs 10 minutes after the session starts and then hourly) runs `/usr/libexec/sfmenu/sfupdate-check`. Each add-on registers itself in `/usr/share/sfupdate/repos.d/sfmenu` and ships its own copy of the script; the first run of a day checks every registered add-on in one go (`https://api.github.com/repos/<repo>/releases/latest`, no account or token, so only public repositories), the others find it done (state and lock in `~/.cache/sfupdate`). A newer version is kept in dconf `/apps/sfupdate/available/<package>` for the apps and announced once per version with a notification whose tap action opens the release page in the browser. On every run, and right after an install, notices for versions now installed are withdrawn.

## Something went wrong?

Commands below go in the **Terminal** app (turn on **Settings > Developer tools** first); `devel-su` asks for the developer password you set there. Removing the add-on (see Uninstall) always puts the phone back the way it was.

- **A slider in the top menu is missing or does not work**: restart the home screen by restarting the phone. The flashlight and call music bars are hidden on purpose while the light is off or no app call runs.
- **Settings > Sounds and feedback does not open or looks wrong**: `devel-su /usr/libexec/sfmenu/sfmenu-apply restore` puts Jolla's own page back at once (and the stock top menu sliders at the next restart). To go back to the stock sliders: `devel-su /usr/libexec/sfmenu/sfmenu-apply restore`, then restart the phone (`devel-su /usr/libexec/sfmenu/sfmenu-apply apply` brings the compact bars back).

## Uninstall

In the Terminal: `devel-su pkcon remove sfmenu`. The original sliders come back at the next start of the home screen, and the alarm slider leaves Settings (the alarm keeps the volume you set; set it to 100% first to go back to the stock level).

## License

MIT, see [LICENSE](LICENSE). Not affiliated with Jolla.
