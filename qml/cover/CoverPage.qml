// SPDX-License-Identifier: GPL-3.0-only
import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    Column {
        anchors.centerIn: parent
        width: parent.width - 2 * Theme.paddingLarge
        spacing: Theme.paddingMedium

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Quiet Hours")
            color: Theme.secondaryHighlightColor
            font.pixelSize: Theme.fontSizeSmall
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: app.profileText(app.profile)
            color: Theme.highlightColor
            font.pixelSize: Theme.fontSizeLarge
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: !app.settings.enabled ? qsTr("Schedule off")
                  : !app.scheduleSet ? qsTr("Schedule not set")
                  : app.timeText(app.settings.start) + " - " + app.timeText(app.settings.end)
            color: Theme.secondaryColor
            font.pixelSize: Theme.fontSizeExtraSmall
        }
    }

    CoverActionList {
        CoverAction {
            // Flip between ringing and silent until the next scheduled switch.
            iconSource: app.profile === "silent" ? "image://theme/icon-cover-unmute" : "image://theme/icon-cover-mute"
            onTriggered: app.setProfile(app.profile === "silent" ? "general" : "silent")
        }
    }
}
