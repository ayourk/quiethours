// SPDX-License-Identifier: GPL-3.0-only
import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import Nemo.DBus 2.0
import "pages"

ApplicationWindow {
    id: app

    // Settings shared with the backend (/usr/libexec/quiethours/quiet-hours reads the same keys).
    property alias settings: settings
    property string profile: ""             // the phone's sound profile right now ("general", "silent", ...)

    ConfigurationGroup {
        id: settings
        path: "/apps/quiethours"
        // The defaults must match /usr/libexec/quiethours/quiet-hours.
        property bool enabled: false
        property int start: -1              // minutes after midnight; -1 = not set (no default schedule)
        property int end: -1
        property string days: ""            // 1 = Monday ... 7 = Sunday; the days quiet hours start on
        property bool alerts: false         // emergency alerts follow Silent (opt-in)
    }

    DBusInterface {
        id: profiled
        bus: DBus.SessionBus
        service: "com.nokia.profiled"
        path: "/com/nokia/profiled"
        iface: "com.nokia.profiled"
        signalsEnabled: true
        function profile_changed(changed, active, name, values) {
            if (active) app.profile = name
        }
        Component.onCompleted: typedCall("get_profile", [], function (name) { app.profile = name })
    }

    // Saving needs nothing more: the app runs sandboxed, and quiethours-settings.path (outside the sandbox) notices
    // the dconf change and has the backend rebuild the timed events and apply.

    function setProfile(name) { profiled.call("set_profile", [name]) }

    function hasDay(d) { return settings.days.indexOf(String(d)) >= 0 }

    function toggleDay(d) {
        var out = ""
        for (var i = 1; i <= 7; i++) {
            if ((i === d) !== hasDay(i)) out += String(i)
        }
        settings.days = out
    }

    // The same rule as the backend: quiet from `start` on a chosen day until `end` (next day when overnight).
    // Both times and at least one day chosen; until then nothing is scheduled.
    readonly property bool scheduleSet: settings.start >= 0 && settings.end >= 0
                                        && settings.start !== settings.end && settings.days !== ""

    function quietAt(date) {
        if (!settings.enabled || !scheduleSet) return false
        var dow = date.getDay() === 0 ? 7 : date.getDay()
        var prev = dow === 1 ? 7 : dow - 1
        var t = date.getHours() * 60 + date.getMinutes()
        if (settings.start < settings.end)
            return hasDay(dow) && t >= settings.start && t < settings.end
        return (hasDay(dow) && t >= settings.start) || (hasDay(prev) && t < settings.end)
    }

    function timeText(minutes) {
        if (minutes < 0) return qsTr("Not set")
        var d = new Date(2000, 0, 1, Math.floor(minutes / 60), minutes % 60)
        return Format.formatDate(d, Formatter.TimeValue)
    }

    function profileText(name) {
        if (name === "silent") return qsTr("Silent")
        if (name === "general") return qsTr("Ringing")
        if (name === "") return "-"
        return name.charAt(0).toUpperCase() + name.slice(1)
    }

    initialPage: Component { MainPage { } }
    cover: Qt.resolvedUrl("cover/CoverPage.qml")
    allowedOrientations: defaultAllowedOrientations
}
