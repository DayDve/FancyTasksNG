/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami

import "../ui/code/singletones"

// Puts a numeric setting back to its default (main.xml, via its
// cfg_<key>Default). Greyed out while it already is; the tooltip names the
// default, in the unit the setting is shown in.
Button {
    id: resetButton

    required property ConfigPage page
    required property string key
    // After the number: "%", " px"…
    property string suffix: ""
    // For a value shown as words (0 = "As many as fit"): returns the text.
    property var textFromValue: null
    // Off for a slider with no number by it: a number would mean nothing.
    property bool valueShown: true

    readonly property var defaultValue: page["cfg_" + key + "Default"]
    readonly property string defaultText: textFromValue ? textFromValue(defaultValue)
        : Number(defaultValue).toLocaleString(Qt.locale(), "f", 0) + suffix

    icon.name: "edit-reset"
    display: AbstractButton.IconOnly
    flat: true
    text: valueShown ? Wrappers.i18nc("A reset button's tooltip; %1 is the default value with its unit", "Reset to the default value (%1)", defaultText)
        : Wrappers.i18nc("A reset button's tooltip", "Reset to the default value")
    enabled: page["cfg_" + key] !== defaultValue
    onClicked: page["cfg_" + key] = defaultValue

    ToolTip.text: text
    ToolTip.visible: hovered
    ToolTip.delay: Kirigami.Units.toolTipDelay
}
