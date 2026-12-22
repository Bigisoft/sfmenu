# QML and shell scripts only
BuildArch:  noarch
AutoReqProv: no

Name:       sfmenu
Version:    %{?ver}%{!?ver:0.0.0}
Release:    1
Summary:    Compact Android-style sliders in the top menu
License:    MIT
URL:        https://github.com/Bigisoft/sfmenu
Requires:   lipstick-jolla-home-qt5
Requires:   jolla-settings-system
Requires:   dconf
Requires:   python3-base
Requires:   glib2
Requires(post): oneshot
Requires(preun): util-linux

%description
Replaces the tall sliders in the Sailfish OS top menu (screen brightness,
media volume, ringtone volume and, with sftorch, flashlight brightness)
with slim rounded bars, Android style: the icon sits inside the bar, the
filled part shows the level and the percentage shows while dragging. Adds
an alarm volume bar (the alarm has its own volume, which Sailfish OS has no
setting for). The home screen loads the change at its next start. Made for
Jolla phones.

%install
rm -rf %{buildroot}
for f in CompactBar BrightnessBar FlashlightBar MediaVolumeBar RingtoneBar AlarmBar; do
    install -D -m 644 %{_sourcedir}/qml/$f.qml %{buildroot}/usr/share/sfmenu/$f.qml
done
install -D -m 755 %{_sourcedir}/sfmenu-apply %{buildroot}/usr/libexec/sfmenu/sfmenu-apply
install -D -m 644 %{_sourcedir}/sfmenu.json %{buildroot}/usr/share/jolla-settings/entries/sfmenu.json
install -D -m 755 %{_sourcedir}/sfmenu-topmenu %{buildroot}/usr/lib/oneshot.d/sfmenu-topmenu
install -D -m 755 %{_sourcedir}/sfupdate-check %{buildroot}/usr/libexec/%{name}/sfupdate-check
install -D -m 644 %{_sourcedir}/%{name}-update.service %{buildroot}/usr/lib/systemd/user/%{name}-update.service
install -D -m 644 %{_sourcedir}/%{name}-update.timer %{buildroot}/usr/lib/systemd/user/%{name}-update.timer
install -D -m 644 %{_sourcedir}/%{name}.repo %{buildroot}/usr/share/sfupdate/repos.d/%{name}

%post
# daily update check: enabled for every user, started in the running session
# (it also takes away an update notice right after the update is installed)
systemctl --global enable %{name}-update.timer >/dev/null 2>&1 || :
if loginctl list-sessions 2>/dev/null | grep -q seat0; then
    systemctl-user daemon-reload >/dev/null 2>&1 || :
    systemctl-user start %{name}-update.timer >/dev/null 2>&1 || :
    systemctl-user start --no-block %{name}-update.service >/dev/null 2>&1 || :
fi
if [ "$1" -eq 1 ]; then
    # the alarm bar goes into the user's top menu, written by the user (a
    # per-user dconf setting): now if a session runs, else at the next
    # login. Only on first install: if it is removed later it stays removed.
    add-oneshot --all-users --now sfmenu-topmenu >/dev/null 2>&1 || :
fi
exit 0

# point the slider entries at the compact bars, after our install and after
# every update of a package that owns one of the entry files (an OS update
# or an sftorch update puts the original back). Never restarts anything.
%triggerin -- jolla-settings-system
/usr/libexec/sfmenu/sfmenu-apply apply >/dev/null 2>&1 || :
exit 0

%triggerin -- jolla-settings-system-brightness
/usr/libexec/sfmenu/sfmenu-apply apply >/dev/null 2>&1 || :
exit 0

%triggerin -- sftorch
/usr/libexec/sfmenu/sfmenu-apply apply >/dev/null 2>&1 || :
exit 0

%preun
if [ "$1" -eq 0 ]; then
    if loginctl list-sessions 2>/dev/null | grep -q seat0; then
        systemctl-user stop %{name}-update.timer %{name}-update.service >/dev/null 2>&1 || :
    fi
    systemctl --global disable %{name}-update.timer >/dev/null 2>&1 || :
fi
if [ "$1" -eq 0 ]; then
    /usr/libexec/sfmenu/sfmenu-apply restore >/dev/null 2>&1 || :
    for u in $(getent group users | cut -d: -f4 | tr ',' ' '); do
        su -l "$u" -c '/usr/lib/oneshot.d/sfmenu-topmenu remove' >/dev/null 2>&1 || :
    done
    rm -f /etc/oneshot.d/*/sfmenu-topmenu
fi
exit 0

%files
%dir /usr/libexec/%{name}
/usr/libexec/%{name}/sfupdate-check
/usr/lib/systemd/user/%{name}-update.service
/usr/lib/systemd/user/%{name}-update.timer
%dir /usr/share/sfupdate
%dir /usr/share/sfupdate/repos.d
/usr/share/sfupdate/repos.d/%{name}
%defattr(-,root,root,-)
/usr/share/sfmenu
/usr/libexec/sfmenu
/usr/share/jolla-settings/entries/sfmenu.json
/usr/lib/oneshot.d/sfmenu-topmenu
