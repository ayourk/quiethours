# -*- mode: sh -*-
# Quiet Hours (package quiethours): its sandbox may talk to the profile daemon on the session bus, to show the sound
# profile and for Ring now / Silence now. Nothing else is added to the base sandbox, which already covers the app's
# own settings (dconf).
dbus-user.talk com.nokia.profiled
