// SPDX-License-Identifier: GPL-3.0-only
// The stock time picker dialog plus tick marks: 60 on the outer (minute) ring, longer every 5 minutes, and 12 on the
// inner (hour) ring, longer at 12, 3, 6 and 9, so a drag around the circle has something to aim at. The ring
// geometry follows Sailfish.Silica's TimePicker: each ring is one _trackWidth wide, minutes outermost, both measured
// clockwise from 12 o'clock.
import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: dialog

    property int hour
    property int minute

    allowedOrientations: Orientation.All

    Column {
        width: parent.width
        spacing: Theme.paddingLarge

        DialogHeader { }

        TimePicker {
            id: picker
            anchors.horizontalCenter: parent.horizontalCenter

            Canvas {
                id: ticks
                anchors.fill: parent
                enabled: false                  // drawing only; touches go to the picker
                opacity: 0.7
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                function tick(ctx, c, angle, r1, r2) {
                    var s = Math.sin(angle), k = Math.cos(angle)
                    ctx.beginPath()
                    ctx.moveTo(c + r1 * s, c - r1 * k)
                    ctx.lineTo(c + r2 * s, c - r2 * k)
                    ctx.stroke()
                }

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    var c = width / 2
                    var t = picker._trackWidth
                    var thin = Math.max(1, Math.round(Theme.pixelRatio))
                    ctx.strokeStyle = Theme.primaryColor
                    ctx.lineCap = "round"
                    // minutes: outer ring [c - t, c], ticks hang inward from its outer edge
                    for (var m = 0; m < 60; m++) {
                        var five = m % 5 === 0
                        ctx.lineWidth = five ? 2 * thin : thin
                        tick(ctx, c, m * Math.PI / 30, c - t * 0.06, c - t * (five ? 0.42 : 0.2))
                    }
                    // hours: inner ring [c - 2t, c - t], ticks hang inward from its outer edge (clear of the
                    // time readout in the middle)
                    for (var h = 0; h < 12; h++) {
                        var quarter = h % 3 === 0
                        ctx.lineWidth = quarter ? 2 * thin : thin
                        tick(ctx, c, h * Math.PI / 6, c - t - t * 0.08, c - t - t * (quarter ? 0.45 : 0.28))
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                text: app.timeText(picker.hour * 60 + picker.minute)
                color: Theme.highlightColor
                font.pixelSize: Theme.fontSizeHuge
            }
        }
    }

    onOpened: {
        picker.hour = hour
        picker.minute = minute
    }

    onDone: {
        if (result === DialogResult.Accepted) {
            hour = picker.hour
            minute = picker.minute
        }
    }
}
