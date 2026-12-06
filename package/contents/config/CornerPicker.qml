/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

import "../ui/code/singletones"

// A corner of a task button to pick, drawn as a square with a choice in each
// corner: 0 top left, 1 top right, 2 bottom left, 3 bottom right. The corner
// another badge has can't be picked.
ColumnLayout {
    id: picker

    property string text
    property int corner: 1
    property int takenCorner: -1
    signal picked(int corner)

    spacing: Kirigami.Units.smallSpacing

    Label {
        Layout.alignment: Qt.AlignHCenter
        text: picker.text
    }

    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: cornerGrid.implicitWidth + Kirigami.Units.smallSpacing * 2
        implicitHeight: cornerGrid.implicitHeight + Kirigami.Units.smallSpacing * 2
        radius: Kirigami.Units.cornerRadius
        color: "transparent"
        border.color: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.3)

        GridLayout {
            id: cornerGrid
            anchors.centerIn: parent
            columns: 2
            columnSpacing: Kirigami.Units.gridUnit
            rowSpacing: Kirigami.Units.gridUnit

            ButtonGroup { id: cornerGroup }

            Repeater {
                model: [
                    Wrappers.i18nc("A corner of a task button", "Top left"),
                    Wrappers.i18nc("A corner of a task button", "Top right"),
                    Wrappers.i18nc("A corner of a task button", "Bottom left"),
                    Wrappers.i18nc("A corner of a task button", "Bottom right")
                ]
                RadioButton {
                    id: cornerButton
                    required property int index
                    required property string modelData
                    ButtonGroup.group: cornerGroup
                    enabled: cornerButton.index !== picker.takenCorner
                    checked: cornerButton.index === picker.corner
                    onToggled: if (checked) picker.picked(cornerButton.index)
                    Accessible.name: picker.text + " " + cornerButton.modelData
                    ToolTip.text: cornerButton.modelData
                    ToolTip.visible: cornerButton.hovered
                    ToolTip.delay: Kirigami.Units.toolTipDelay
                }
            }
        }
    }
}
