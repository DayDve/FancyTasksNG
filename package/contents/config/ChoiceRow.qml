/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

// One choice of a few short ones, all in sight: radio buttons in a row that
// wraps in a narrow window. `choices` are the texts, `currentIndex` the
// chosen one; activated() reports a choice the user made.
WrapRow {
    id: choiceRow

    property var choices: []
    property int currentIndex: 0
    signal activated(int index)

    Repeater {
        model: choiceRow.choices
        RadioButton {
            required property string modelData
            required property int index
            text: modelData
            checked: choiceRow.currentIndex === index
            onToggled: if (checked) choiceRow.activated(index)
        }
    }
}
