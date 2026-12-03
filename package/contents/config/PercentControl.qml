/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A setting in percent: a slider to set it by eye, a spin box for the
// exact number, and a reset to the default.
RowLayout {
    id: control

    required property ConfigPage page
    required property string key
    property int from: 0
    property int to: 100
    // The spin box's step; the slider moves freely and is rounded to it.
    property int stepSize: 1

    readonly property int value: page["cfg_" + key]
    function set(value: int): void {
        control.page["cfg_" + control.key] = Math.round(value / control.stepSize) * control.stepSize;
    }

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    Slider {
        Layout.fillWidth: true
        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
        Layout.preferredWidth: Kirigami.Units.gridUnit * 6
        // Shrinks in a narrow window, never wider than its preferred width.
        Layout.maximumWidth: Kirigami.Units.gridUnit * 6
        from: control.from
        to: control.to
        // No stepSize: with it the style draws a tick per step.
        value: control.value
        onMoved: control.set(value)
    }
    SpinBox {
        from: control.from
        to: control.to
        stepSize: control.stepSize
        editable: true
        value: control.value
        onValueModified: control.page["cfg_" + control.key] = value
        textFromValue: (value, locale) => value + "%"
        valueFromText: (text, locale) => parseInt(text)
    }
    ResetButton {
        page: control.page
        key: control.key
        suffix: "%"
    }
}
