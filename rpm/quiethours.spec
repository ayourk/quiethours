Name:       quiethours
Version:    0.1.2
Release:    1
Summary:    Silence the phone on a weekly schedule
# GPLv3 is the spelling Sailfish's rpmlint accepts (SailfishOS:Chum checks it); the files say GPL-3.0-only.
License:    GPLv3
BuildArch:  noarch
Source0:    %{name}-%{version}.tar.gz
Requires:   libsailfishapp-launcher
Requires:   sailfishsilica-qt5
Requires:   nemo-qml-plugin-dbus-qt5
Requires:   libngf-qt5-declarative
Requires:   nemo-qml-plugin-configuration-qt5
Requires:   timed-qt5-tools
Requires:   dconf
Requires:   profiled
# The alert rule, the sandbox rule and the event names it relies on are from Sailfish OS 5.2.
Requires:   sailfish-version >= 5.2.0
URL:        https://github.com/ayourk/quiethours

%description
I created this so that my phone stays silent while I'm at work. I work from
home and can't have ringtones blaring while I'm receiving incoming calls. I
kept forgetting to come back off silent after work and this is the result.

Quiet Hours switches the sound profile to Silent at a set time on chosen days
and back to ringing afterward. The switches are timed events, so they happen on
time even while the phone sleeps. Optionally (off unless turned on in the app)
emergency alerts (cell broadcast) honor Silent as well: on Silent they show and
vibrate but play no tone.

%if 0%{?_chum}
Title: Quiet Hours
Type: desktop-application
DeveloperName: Aaron Yourk
Categories:
 - Utility
Custom:
  Repo: https://github.com/ayourk/quiethours
PackageIcon: https://github.com/ayourk/quiethours/raw/master/icons/quiethours.svg
Links:
  Homepage: https://github.com/ayourk/quiethours
  Bugtracker: https://github.com/ayourk/quiethours/issues
%endif

%prep
%setup -q

%build

%install
install -D -m 644 quiethours.desktop %{buildroot}%{_datadir}/applications/quiethours.desktop
for f in qml/quiethours.qml qml/pages/MainPage.qml qml/pages/TimeDialog.qml qml/cover/CoverPage.qml; do
    install -D -m 644 $f %{buildroot}%{_datadir}/%{name}/$f
done
install -D -m 755 libexec/quiet-hours %{buildroot}/usr/libexec/%{name}/quiet-hours
for u in quiethours-schedule.service quiethours-changed.service quiethours-settings.path; do
    install -D -m 644 systemd/$u %{buildroot}/usr/lib/systemd/user/$u
done
mkdir -p %{buildroot}/usr/lib/systemd/user/post-user-session.target.wants
for u in quiethours-schedule.service quiethours-settings.path; do
    ln -s ../$u %{buildroot}/usr/lib/systemd/user/post-user-session.target.wants/$u
done
# The app is sandboxed; this adds only the profile daemon to its base sandbox.
install -D -m 644 sailjail/quiethours.profile %{buildroot}%{_sysconfdir}/sailjail/permissions/quiethours.profile
# The alert rule is opt-in: ngfd reads it through this link only while the app has copied it to the user's
# data folder (the device owner on Sailfish OS is always defaultuser). A link to a missing file is ignored.
install -D -m 644 ngfd/quiethours-cellbroadcast.ini \
    %{buildroot}%{_datadir}/%{name}/ngfd/quiethours-cellbroadcast.ini
mkdir -p %{buildroot}%{_datadir}/ngfd/events.d
ln -s /home/defaultuser/.local/state/quiethours/quiethours-cellbroadcast.ini \
    %{buildroot}%{_datadir}/ngfd/events.d/quiethours-cellbroadcast.ini
for s in 86x86 108x108 128x128 172x172; do
    install -D -m 644 icons/$s/quiethours.png %{buildroot}%{_datadir}/icons/hicolor/$s/apps/quiethours.png
done

%files
%license LICENSE
%doc README.md
%{_datadir}/applications/quiethours.desktop
%{_datadir}/%{name}
/usr/libexec/%{name}
/usr/lib/systemd/user/quiethours-schedule.service
/usr/lib/systemd/user/quiethours-changed.service
/usr/lib/systemd/user/quiethours-settings.path
/usr/lib/systemd/user/post-user-session.target.wants/quiethours-schedule.service
/usr/lib/systemd/user/post-user-session.target.wants/quiethours-settings.path
%config %{_sysconfdir}/sailjail/permissions/quiethours.profile
%{_datadir}/icons/hicolor/*/apps/quiethours.png
%{_datadir}/ngfd/events.d/quiethours-cellbroadcast.ini

# On an upgrade, refresh the user's copy of the alert rule (only if the user turned the option on), then restart
# ngfd, which reads its rules only at start.
%post
r=/home/defaultuser/.local/state/quiethours/quiethours-cellbroadcast.ini
if [ -f "$r" ] && ! cmp -s %{_datadir}/%{name}/ngfd/quiethours-cellbroadcast.ini "$r"; then
    cp %{_datadir}/%{name}/ngfd/quiethours-cellbroadcast.ini "$r" && chown defaultuser: "$r" || :
fi
systemctl-user try-restart ngfd.service >/dev/null 2>&1 || :
# Start watching the settings in the running session (later sessions start it themselves).
systemctl-user daemon-reload >/dev/null 2>&1 || :
systemctl-user start quiethours-settings.path >/dev/null 2>&1 || :

%preun
if [ "$1" = 0 ]; then
    systemctl-user stop quiethours-settings.path >/dev/null 2>&1 || :
fi

%postun
systemctl-user try-restart ngfd.service >/dev/null 2>&1 || :

%changelog
* Thu Dec 17 2026 Aaron Yourk <ayourk@gmail.com> - 0.1.2-1
- Emergency alerts can honor Silent (opt-in switch, off by default): an ngfd rule drops the cell broadcast
  attention tone while the profile is Silent (pop-up and vibration stay); other profiles unchanged. Covers the
  one-time variant Sailfish OS 5.3 adds; critical alerts there are left alone.
- First public release: quiet hours are off and no schedule is set until the user chooses times and days.
- The app runs sandboxed (Sailjail): only its own settings and the sound profile. A path unit outside the sandbox
  notices settings changes and rebuilds the schedule only when Quiet Hours' own settings changed.
- "Test ring and vibrate" button: plays what an incoming call would do now with the current profile, for 6 seconds.
- Quiet hours switched off no longer set the ringing profile at every login; only the moment they are turned off.
- License text and README included.

* Sat Nov 07 2026 Aaron Yourk <ayourk@gmail.com> - 0.1.1-1
- Time picker with tick marks: 60 on the minute ring (longer every 5), 12 on the hour ring.

* Sat Nov 07 2026 Aaron Yourk <ayourk@gmail.com> - 0.1.0-1
- First release: schedule switch, start/end times, days, profile now, cover toggle.
