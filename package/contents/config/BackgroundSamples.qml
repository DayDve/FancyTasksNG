/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

import "../ui/code/singletones"
import "previewtasks.js" as PreviewTasks

// A bit of panel with a task button in each state, its state named under
// it: the background settings (Main › Background) as the panel shows them.
// Drawn by the widget's own delegates (PreviewPanel), the same icon (KDE's,
// tied to no app) in each, so only the state tells them apart.
ColumnLayout {
    id: samples

    required property var cfgPage
    readonly property alias panelHeight: samplePanel.height

    // The page's settings, as icons only (the samples are buttons, not the
    // whole panel layout) and without the hover zoom (it would lift the
    // hovered icon out of the panel); the buttons keep the panel's spacing.
    readonly property var settings: new Proxy({}, {
        get: (target, name) => {
            switch (String(name)) {
            case "cfg_iconOnly":
                return 1;
            case "cfg_taskHoverEffect":
            case "cfg_fill":
                return false;
            }
            return samples.cfgPage[name];
        }
    })
    readonly property var sampleStates: [
        { text: Wrappers.i18nc("Task state, under a sample button", "Active"), state: { IsActive: true } },
        { text: Wrappers.i18nc("Task state, under a sample button", "Inactive"), state: {} },
        { text: Wrappers.i18nc("Task state, under a sample button", "Minimized"), state: { IsMinimized: true } },
        { text: Wrappers.i18nc("Task state, under a sample button; two short lines", "Under\nthe cursor"), state: {} },
        { text: Wrappers.i18nc("Task state, under a sample button; two short lines", "Demands\nattention"), state: { IsDemandingAttention: true } }
    ]

    spacing: Kirigami.Units.smallSpacing / 2

    ListModel {
        id: sampleModel
        Component.onCompleted: {
            for (const s of samples.sampleStates)
                sampleModel.append(PreviewTasks.mockTask("kde", "", s.state));
        }
    }
    PreviewPanel {
        id: samplePanel
        Layout.preferredWidth: samplePanel.taskList.contentWidth
        // As thick as a real panel, so the buttons are wide enough for the
        // names under them.
        Layout.preferredHeight: Kirigami.Units.gridUnit * 3.2
        cfgPage: samples.settings
        location: PlasmaCore.Types.BottomEdge
        previewModel: sampleModel
        activeRow: 0
        hoveredRow: 3
    }
    // A name under each button, centered on it: where the panel's layout
    // put the button (its frame and the margins between buttons make them
    // narrower than a fifth of the panel).
    Item {
        id: names
        Layout.preferredWidth: samplePanel.width
        Layout.preferredHeight: names.childrenRect.height

        // Bumped once the panel has laid its buttons out again, to place
        // the names anew (mapToItem() isn't followed by a binding).
        property int relayout: 0
        Timer {
            id: relayoutTimer
            interval: 0
            onTriggered: names.relayout++
        }
        Connections {
            target: samplePanel.taskList
            function onWidthChanged(): void { relayoutTimer.restart(); }
            function onChildrenChanged(): void { relayoutTimer.restart(); }
        }
        Component.onCompleted: relayoutTimer.restart()

        // The delegate of a row.
        function buttonAt(row: int): Item {
            for (const child of samplePanel.taskList.children) {
                if (child.hasOwnProperty("winIdList") && child.index === row)
                    return child;
            }
            return null;
        }

        Repeater {
            model: samples.sampleStates
            Label {
                id: name
                required property var modelData
                required property int index
                x: {
                    names.relayout;
                    const button = names.buttonAt(name.index);
                    return button ? Math.round(button.mapToItem(names, button.width / 2, 0).x - width / 2) : 0;
                }
                horizontalAlignment: Text.AlignHCenter
                text: name.modelData.text
                font.pointSize: Math.round(Kirigami.Theme.smallFont.pointSize * 0.85 * 10) / 10
                opacity: 0.8
            }
        }
    }
}
