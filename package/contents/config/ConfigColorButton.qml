/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami

import "../ui/code/singletones"

// A color setting: a square button as tall as a field, the color in a
// swatch on it (a see-through color over a checkerboard); a click opens the
// color dialog. Reports a picked color through edited().
Button {
    id: colorButton

    required property color value
    signal edited(color picked)

    // Square, also when a row makes it as tall as the field next to it.
    implicitWidth: height > 0 ? height : implicitHeight
    text: Wrappers.i18n("Choose a color")
    display: AbstractButton.IconOnly
    ToolTip.text: text
    ToolTip.visible: hovered
    ToolTip.delay: Kirigami.Units.toolTipDelay

    // The swatch: a checkerboard under the color shows its transparency.
    Item {
        anchors.centerIn: parent
        width: Math.round(parent.height * 0.55)
        height: width
        opacity: colorButton.enabled ? 1 : 0.4
        clip: true

        Grid {
            anchors.fill: parent
            columns: 4
            visible: colorButton.value.a < 1
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    width: colorButton.height * 0.55 / 4
                    height: width
                    color: (Math.floor(index / 4) + index) % 2 ? "#ffffff" : "#c0c0c0"
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: Kirigami.Units.cornerRadius / 2
            color: colorButton.value
            border.width: 1
            border.color: Qt.alpha(Kirigami.Theme.textColor, 0.3)
        }
    }

    onClicked: dialog.open()

    ColorDialog {
        id: dialog
        selectedColor: colorButton.value
        options: ColorDialog.ShowAlphaChannel
        onAccepted: {
            if (!Qt.colorEqual(selectedColor, colorButton.value))
                colorButton.edited(selectedColor);
        }
    }
}
