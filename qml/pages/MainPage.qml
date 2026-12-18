// SPDX-License-Identifier: GPL-3.0-only
import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.Ngf 1.0

Page {
    id: page
    property date now: new Date()

    // Test: what an incoming call would do right now. ngfd's own "ringtone" event follows the current profile (ring
    // only if ringing is on, vibrate only if vibration is on), so the test shows exactly that. Stops after 6 seconds.
    NonGraphicalFeedback {
        id: ringTest
        event: "ringtone"
    }
    Timer {
        id: ringTestTimer
        interval: 6000
        onTriggered: page.stopTest()
    }
    property bool testing: false
    function startTest() { testing = true; ringTest.play(); ringTestTimer.restart() }
    function stopTest() { ringTestTimer.stop(); ringTest.stop(); testing = false }
    Component.onDestruction: if (testing) ringTest.stop()
    Connections {
        target: Qt.application
        onActiveChanged: if (!Qt.application.active && page.testing) page.stopTest()
    }

    Timer {
        interval: 30000; running: Qt.application.active; repeat: true; triggeredOnStart: true
        onTriggered: page.now = new Date()
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        PullDownMenu {
            MenuItem {
                text: qsTr("Ring now")
                onClicked: app.setProfile("general")
            }
            MenuItem {
                text: qsTr("Silence now")
                onClicked: app.setProfile("silent")
            }
        }

        Column {
            id: column
            width: parent.width

            PageHeader { title: qsTr("Quiet Hours") }

            TextSwitch {
                text: qsTr("Quiet hours")
                description: !app.settings.enabled ? qsTr("Off: the sound profile is left as you set it.")
                             : !app.scheduleSet ? qsTr("Set both times and at least one day below.")
                             : qsTr("The phone is silent during the hours below and rings the rest of the time.")
                checked: app.settings.enabled
                automaticCheck: false
                onClicked: app.settings.enabled = !app.settings.enabled
            }

            ValueButton {
                label: qsTr("Silent from")
                value: app.timeText(app.settings.start)
                enabled: app.settings.enabled
                onClicked: pick(app.settings.start, function (m) { app.settings.start = m })
            }

            ValueButton {
                label: qsTr("Ringing again at")
                value: app.timeText(app.settings.end)
                    + (app.settings.end >= 0 && app.settings.end < app.settings.start ? " " + qsTr("(next day)") : "")
                enabled: app.settings.enabled
                onClicked: pick(app.settings.end, function (m) { app.settings.end = m })
            }

            SectionHeader { text: qsTr("Days") }

            Repeater {
                model: 7
                TextSwitch {
                    // index 0 = Monday; Qt's dayName counts from Sunday = 0
                    text: Qt.locale().dayName((index + 1) % 7, Locale.LongFormat)
                    checked: app.hasDay(index + 1)
                    automaticCheck: false
                    enabled: app.settings.enabled
                    onClicked: app.toggleDay(index + 1)
                }
            }

            SectionHeader { text: qsTr("Emergency alerts") }

            TextSwitch {
                text: qsTr("Follow Silent")
                description: app.settings.alerts
                             ? qsTr("While the phone is on Silent, emergency alerts show and vibrate but play no tone.")
                             : qsTr("Emergency alerts play their tone even on Silent, as the phone does by default. Turn on to let Silent mute them too: you could miss an alert.")
                checked: app.settings.alerts
                automaticCheck: false
                onClicked: app.settings.alerts = !app.settings.alerts
            }

            SectionHeader { text: qsTr("Now") }

            DetailItem {
                label: qsTr("Sound profile")
                value: app.profileText(app.profile)
            }
            DetailItem {
                label: qsTr("Schedule")
                value: !app.settings.enabled ? qsTr("Off")
                       : !app.scheduleSet ? qsTr("Not set")
                       : app.quietAt(page.now) ? qsTr("Quiet hours") : qsTr("Normal")
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.testing ? qsTr("Stop test") : qsTr("Test ring and vibrate")
                onClicked: page.testing ? page.stopTest() : page.startTest()
            }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                topPadding: Theme.paddingMedium
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryHighlightColor
                text: qsTr("Plays what an incoming call would do right now with the current sound profile, for 6 seconds: your ringtone if ringing is on, vibration if vibration is on.")
            }
        }
        VerticalScrollDecorator { }
    }

    function pick(minutes, done) {
        if (minutes < 0) minutes = page.now.getHours() * 60       // not set yet: start the dial at this hour
        var dialog = pageStack.push(Qt.resolvedUrl("TimeDialog.qml"),
                                    { hour: Math.floor(minutes / 60), minute: minutes % 60 })
        dialog.accepted.connect(function () { done(dialog.hour * 60 + dialog.minute) })
    }
}
