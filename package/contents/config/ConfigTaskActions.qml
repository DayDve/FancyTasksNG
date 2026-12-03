/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid

import "../ui/code/singletones"
import "../ui/code/tools.js" as TaskTools

// Task actions: what clicks, the mouse wheel and the keyboard do on a task.
ConfigPage {
    id: actionsPage

    // Letter Jump's key, read again once the widget has (re)registered it
    // after Apply.
    Connections {
        target: Plasmoid.configuration
        function onValueChanged(key: string, value: var): void {
            if (key === "keyboardHints")
                letterJumpKeyRead.restart();
        }
    }
    Timer {
        id: letterJumpKeyRead
        interval: 1000
        onTriggered: TaskEntryShortcuts.readLetterJumpKey()
    }
    fullTitle: Wrappers.i18n("Task Actions")
    description: Wrappers.i18nc("A settings section's description", "Settings for what the mouse and the keyboard do on the task buttons.")

    readonly property bool groupsCombined: actionsPage.cfg_groupingStrategy === 1 && actionsPage.cfg_groupPopups

    // Wheel action values (see wheelActionFor in tools.js) and their names.
    readonly property var elsewhereWheelValues: [0, 1, 2, 5]
    readonly property var elsewhereWheelModel: [
        Wrappers.i18n("Does nothing"),
        Wrappers.i18n("Cycles through all tasks"),
        Wrappers.i18n("Cycles through all tasks (skip minimized)"),
        Wrappers.i18n("Adjusts volume of the window")
    ]
    readonly property var groupWheelValues: [6, 1, 2, 3, 4, 5]
    readonly property var groupWheelModel: [
        Wrappers.i18n("Does nothing"),
        Wrappers.i18n("Cycles through all tasks"),
        Wrappers.i18n("Cycles through all tasks (skip minimized)"),
        Wrappers.i18n("Cycles through the group's windows"),
        Wrappers.i18n("Cycles through the group's windows (skip minimized)"),
        Wrappers.i18n("Adjusts the group's volume")
    ]

    readonly property var emptyWheelValues: [0, 1, 2, 5]
    readonly property var emptyWheelModel: [
        Wrappers.i18n("Does nothing"),
        Wrappers.i18n("Cycles through all tasks"),
        Wrappers.i18n("Cycles through all tasks (skip minimized)"),
        Wrappers.i18n("Adjusts volume of the active window")
    ]

    // Whether the wheel adjusts a volume in one of the lists, with or
    // without Ctrl.
    function wheelVolumeIn(ctrl: bool): bool {
        const elsewhere = ctrl ? actionsPage.cfg_wheelCtrlAction : actionsPage.cfg_wheelAction;
        return TaskTools.wheelElsewhereAction(elsewhere) === 5
            || TaskTools.wheelGroupResolved(ctrl ? actionsPage.cfg_wheelCtrlGroupAction : actionsPage.cfg_wheelGroupAction, elsewhere) === 5
            || TaskTools.wheelEmptyResolved(ctrl ? actionsPage.cfg_wheelCtrlEmptyAction : actionsPage.cfg_wheelEmptyAction, elsewhere) === 5;
    }

    function setElsewhereWheel(ctrl: bool, index: int): void {
        const elsewhereKey = ctrl ? "cfg_wheelCtrlAction" : "cfg_wheelAction";
        const groupKey = ctrl ? "cfg_wheelCtrlGroupAction" : "cfg_wheelGroupAction";
        const emptyKey = ctrl ? "cfg_wheelCtrlEmptyAction" : "cfg_wheelEmptyAction";
        // The group and off-the-buttons lists show what the wheel does there
        // now, also when that follows this list; keep it there.
        actionsPage[groupKey] = TaskTools.wheelGroupResolved(actionsPage[groupKey], actionsPage[elsewhereKey]);
        actionsPage[emptyKey] = TaskTools.wheelEmptyResolved(actionsPage[emptyKey], actionsPage[elsewhereKey]);
        actionsPage[elsewhereKey] = actionsPage.elsewhereWheelValues[index];
    }

    function setGroupWheel(ctrl: bool, index: int): void {
        const elsewhereKey = ctrl ? "cfg_wheelCtrlAction" : "cfg_wheelAction";
        const groupKey = ctrl ? "cfg_wheelCtrlGroupAction" : "cfg_wheelGroupAction";
        actionsPage[groupKey] = actionsPage.groupWheelValues[index];
        // An old group-only action does nothing elsewhere; say so.
        if (TaskTools.isGroupWheelAction(actionsPage[elsewhereKey]))
            actionsPage[elsewhereKey] = 0;
    }

    ConfigTabbedPage {
        cfg_page: actionsPage
        // Nothing here changes the task buttons.
        showPreview: false
        // The mouse tab has the wheel on a panel of its own.
        framed: false

        ConfigTab {
            title: Wrappers.i18n("Mouse")
            iconName: "input-mouse"
            // The panels in the middle of the tab, not in the column of a
            // form's fields.
            wideMode: true

            ConfigPanel {
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 56
                // Wide enough for the wheel's lists in full.
                Layout.maximumWidth: Kirigami.Units.gridUnit * 56
                Layout.alignment: Qt.AlignHCenter
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18nc("Mouse button clicks on tasks", "Mouse click")
                }
                // Rows: the left button on the active window's button and on
                // a group button, then the middle button. Cells are placed by
                // hand: a grid skips hidden items and would shift the rest.
                GridLayout {
                    id: clickGrid
                    Layout.fillWidth: true
                    // Too narrow for the places and the lists side by side:
                    // each place on a line of its own, its lists under it.
                    readonly property bool narrow: {
                        let labels = 0;
                        for (const cell of clickGrid.children) {
                            if (cell instanceof Text)
                                labels = Math.max(labels, cell.implicitWidth);
                        }
                        return clickGrid.parent.width < labels + Kirigami.Units.gridUnit * 14 + Kirigami.Units.gridUnit * 2;
                    }
                    columnSpacing: Kirigami.Units.smallSpacing
                    rowSpacing: Kirigami.Units.smallSpacing

                    Label {
                        Layout.row: 0
                        Layout.column: 0
                        text: Wrappers.i18nc("A click, under the Mouse click heading", "On the active window's button")
                    }
                    // Turned off, a click activates the window again: nothing happens.
                    ComboBox {
                        Layout.row: clickGrid.narrow ? 1 : 0
                        Layout.column: clickGrid.narrow ? 0 : 1
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                        model: [Wrappers.i18n("Minimizes the window"), Wrappers.i18n("Does nothing")]
                        currentIndex: actionsPage.cfg_minimizeActiveTaskOnClick ? 0 : 1
                        onActivated: (index) => actionsPage.cfg_minimizeActiveTaskOnClick = index === 0
                    }

                    Label {
                        Layout.row: clickGrid.narrow ? 2 : 1
                        Layout.column: 0
                        text: Wrappers.i18nc("A click, under the Mouse click heading", "On a group button")
                    }
                    ComboBox {
                        Layout.row: clickGrid.narrow ? 3 : 1
                        Layout.column: clickGrid.narrow ? 0 : 1
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                        model: [Wrappers.i18n("Cycles through tasks"), Wrappers.i18n("Shows small window previews"), Wrappers.i18n("Shows large window previews"), Wrappers.i18n("Shows textual list")]
                        currentIndex: actionsPage.cfg_groupedTaskVisualization
                        onActivated: (index) => actionsPage.cfg_groupedTaskVisualization = index
                    }

                    Label {
                        Layout.row: clickGrid.narrow ? 4 : 2
                        Layout.column: 0
                        text: Wrappers.i18nc("A click, under the Mouse click heading", "With the middle button")
                    }
                    ComboBox {
                        id: middleClickAction
                        Layout.row: clickGrid.narrow ? 5 : 2
                        Layout.column: clickGrid.narrow ? 0 : 1
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                        model: [Wrappers.i18n("Does nothing"), Wrappers.i18n("Closes window or group"), Wrappers.i18n("Opens a new window"), Wrappers.i18n("Minimizes/Restores window or group"), Wrappers.i18n("Toggles grouping"), Wrappers.i18n("Brings it to the current virtual desktop")]
                        currentIndex: actionsPage.cfg_middleClickAction
                        onActivated: (index) => actionsPage.cfg_middleClickAction = index
                    }

                    // Only for "Closes window or group": nothing else closes
                    // with it. The animations are played in the icons-only mode.
                    Label {
                        Layout.row: clickGrid.narrow ? 6 : 3
                        Layout.column: 0
                        Layout.leftMargin: Kirigami.Units.gridUnit
                        visible: closeAnimation.visible
                        text: Wrappers.i18n("Closing animation")
                    }
                    AnimationCards {
                        id: closeAnimation
                        Layout.row: clickGrid.narrow ? 7 : 3
                        Layout.column: clickGrid.narrow ? 0 : 1
                        visible: middleClickAction.currentIndex === 1 && actionsPage.cfg_iconOnly === 1
                        choices: [
                            { text: Wrappers.i18nc("No animation", "None"), effect: "" },
                            { text: Wrappers.i18nc("Animation", "Smoke"), effect: "smoke" },
                            { text: Wrappers.i18nc("Animation", "Shatter"), effect: "shatter" }
                        ]
                        currentIndex: actionsPage.cfg_closeAnimation
                        onActivated: (index) => actionsPage.cfg_closeAnimation = index
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    CheckBox {
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18n("Click feedback")
                        checked: actionsPage.cfg_clickFeedback
                        onToggled: actionsPage.cfg_clickFeedback = checked
                    }
                    ConfigHint {
                        info: Wrappers.i18n("On a click, the icon shrinks a little; on a classic panel, the button darkens.")
                    }
                }
            }

            // The wheel options on a panel of their own.
            ConfigPanel {
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 56
                // Wide enough for the wheel's lists in full.
                Layout.maximumWidth: Kirigami.Units.gridUnit * 56
                Layout.alignment: Qt.AlignHCenter
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18n("Mouse wheel")
                }
                // Rows: over a task button, over a group button, off the
                // buttons.
                // Columns: plain wheel, Ctrl+wheel. Cells are placed by hand: a
                // grid skips hidden items and would shift the rest.
                GridLayout {
                    id: wheelGrid
                    Layout.fillWidth: true
                    // Too narrow for the places and the lists side by side:
                    // each place on a line of its own, its lists under it.
                    readonly property bool narrow: {
                        let labels = 0;
                        for (const cell of wheelGrid.children) {
                            if (cell instanceof Text)
                                labels = Math.max(labels, cell.implicitWidth);
                        }
                        return wheelGrid.parent.width < labels + Kirigami.Units.gridUnit * 22 + Kirigami.Units.gridUnit * 2;
                    }
                    columnSpacing: Kirigami.Units.smallSpacing
                    rowSpacing: Kirigami.Units.smallSpacing

                    KeyCheckBox {
                        id: wheelCtrlActionEnabled
                        Layout.row: 0
                        Layout.column: wheelGrid.narrow ? 1 : 2
                        keys: ["Ctrl"]
                        text: Wrappers.i18nc("Mouse wheel with a key held, %1 is the Ctrl key", "With %1")
                        checked: actionsPage.cfg_wheelCtrlActionEnabled
                        onToggled: actionsPage.cfg_wheelCtrlActionEnabled = checked
                    }

                    Label {
                        Layout.row: 1
                        Layout.column: 0
                        Layout.columnSpan: wheelGrid.narrow ? 2 : 1
                        text: Wrappers.i18nc("Mouse wheel", "Over a task button")
                    }
                    ComboBox {
                        Layout.row: wheelGrid.narrow ? 2 : 1
                        Layout.column: wheelGrid.narrow ? 0 : 1
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                        // Narrower in a narrow window; the open list shows the full text.
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                        model: actionsPage.elsewhereWheelModel
                        currentIndex: actionsPage.elsewhereWheelValues.indexOf(TaskTools.wheelElsewhereAction(actionsPage.cfg_wheelAction))
                        onActivated: (index) => actionsPage.setElsewhereWheel(false, index)
                    }
                    ComboBox {
                        Layout.row: wheelGrid.narrow ? 2 : 1
                        Layout.column: wheelGrid.narrow ? 1 : 2
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                        // Narrower in a narrow window; the open list shows the full text.
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                        enabled: wheelCtrlActionEnabled.checked
                        model: actionsPage.elsewhereWheelModel
                        currentIndex: actionsPage.elsewhereWheelValues.indexOf(TaskTools.wheelElsewhereAction(actionsPage.cfg_wheelCtrlAction))
                        onActivated: (index) => actionsPage.setElsewhereWheel(true, index)
                    }

                    Label {
                        id: groupWheelLabel
                        Layout.row: wheelGrid.narrow ? 3 : 2
                        Layout.column: 0
                        Layout.columnSpan: wheelGrid.narrow ? 2 : 1
                        enabled: actionsPage.groupsCombined
                        text: Wrappers.i18nc("Mouse wheel", "Over a group button")
                    }
                    ComboBox {
                        Layout.row: wheelGrid.narrow ? 4 : 2
                        Layout.column: wheelGrid.narrow ? 0 : 1
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                        // Narrower in a narrow window; the open list shows the full text.
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                        enabled: actionsPage.groupsCombined
                        model: actionsPage.groupWheelModel
                        currentIndex: actionsPage.groupWheelValues.indexOf(TaskTools.wheelGroupResolved(actionsPage.cfg_wheelGroupAction, actionsPage.cfg_wheelAction))
                        onActivated: (index) => actionsPage.setGroupWheel(false, index)
                    }
                    ComboBox {
                        Layout.row: wheelGrid.narrow ? 4 : 2
                        Layout.column: wheelGrid.narrow ? 1 : 2
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                        // Narrower in a narrow window; the open list shows the full text.
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                        enabled: actionsPage.groupsCombined && wheelCtrlActionEnabled.checked
                        model: actionsPage.groupWheelModel
                        currentIndex: actionsPage.groupWheelValues.indexOf(TaskTools.wheelGroupResolved(actionsPage.cfg_wheelCtrlGroupAction, actionsPage.cfg_wheelCtrlAction))
                        onActivated: (index) => actionsPage.setGroupWheel(true, index)
                    }
                    ConfigHint {
                        Layout.row: wheelGrid.narrow ? 3 : 2
                        Layout.column: wheelGrid.narrow ? 2 : 3
                        target: groupWheelLabel
                        reason: Wrappers.i18n("Only when the windows of an application are combined into one button.")
                    }

                    Label {
                        Layout.row: wheelGrid.narrow ? 5 : 3
                        Layout.column: 0
                        Layout.columnSpan: wheelGrid.narrow ? 2 : 1
                        text: Wrappers.i18nc("Mouse wheel", "Off the buttons")
                    }
                    ComboBox {
                        Layout.row: wheelGrid.narrow ? 6 : 3
                        Layout.column: wheelGrid.narrow ? 0 : 1
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                        // Narrower in a narrow window; the open list shows the full text.
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                        model: actionsPage.emptyWheelModel
                        currentIndex: actionsPage.emptyWheelValues.indexOf(TaskTools.wheelEmptyResolved(actionsPage.cfg_wheelEmptyAction, actionsPage.cfg_wheelAction))
                        onActivated: (index) => actionsPage.cfg_wheelEmptyAction = actionsPage.emptyWheelValues[index]
                    }
                    ComboBox {
                        Layout.row: wheelGrid.narrow ? 6 : 3
                        Layout.column: wheelGrid.narrow ? 1 : 2
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
                        // Narrower in a narrow window; the open list shows the full text.
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                        enabled: wheelCtrlActionEnabled.checked
                        model: actionsPage.emptyWheelModel
                        currentIndex: actionsPage.emptyWheelValues.indexOf(TaskTools.wheelEmptyResolved(actionsPage.cfg_wheelCtrlEmptyAction, actionsPage.cfg_wheelCtrlAction))
                        onActivated: (index) => actionsPage.cfg_wheelCtrlEmptyAction = actionsPage.emptyWheelValues[index]
                    }
                }

                // Shift changes whose volume the wheel adjusts, wherever it
                // does: shown while one of the lists above is set to it.
                KeyCheckBox {
                    visible: actionsPage.wheelVolumeIn(false) || (wheelCtrlActionEnabled.checked && actionsPage.wheelVolumeIn(true))
                    keys: ["Shift"]
                    text: Wrappers.i18nc("%1 is the Shift key", "With %1 ‒ the system volume instead of a window's or group's")
                    checked: actionsPage.cfg_wheelShiftSystemVolumeEnabled
                    onToggled: actionsPage.cfg_wheelShiftSystemVolumeEnabled = checked
                }
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Keyboard")
            iconName: "input-keyboard"
            framed: false
            wideMode: true

            // Two panels side by side: Plasma's own mode and Letter Jump,
            // each with what it does under its heading.
            // Side by side and of one height; one under the other in a
            // narrow window.
            GridLayout {
                id: keyboardPanels
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Layout.maximumWidth: Kirigami.Units.gridUnit * 40
                Layout.alignment: Qt.AlignHCenter
                // Side by side only when both fit at their own width.
                columns: children.length > 1 && width >= children[0].implicitWidth + children[1].implicitWidth + columnSpacing ? 2 : 1
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.largeSpacing

                ConfigPanel {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    RowLayout {
                        Kirigami.Heading {
                            level: 4
                            type: Kirigami.Heading.Type.Primary
                            text: Wrappers.i18nc("Heading: the keyboard shortcuts that activate a task by its number", "Meta+1…9")
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Activating a task's window by a keyboard shortcut. The standard mechanism of Plasma's task manager. By default, Meta+1..9")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: taskEntryShortcuts
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18nc("Turns a keyboard mode on", "Enable")
                            checked: actionsPage.cfg_taskEntryShortcuts
                            onToggled: actionsPage.cfg_taskEntryShortcuts = checked
                        }
                        // The keys are set there, one shortcut per task.
                        Button {
                            icon.name: "configure-shortcuts"
                            text: Wrappers.i18nc("@action:button opens the global shortcuts in System Settings", "Shortcuts…")
                            onClicked: KCM.KCMLauncher.openSystemSettings("kcm_keys", TaskEntryShortcuts.componentName)
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: taskEntryShortcuts.checked
                            text: Wrappers.i18nc("Shortcut keys shown on tasks", "Show hints")
                            checked: actionsPage.cfg_showTaskNumbers
                            onToggled: actionsPage.cfg_showTaskNumbers = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18nc("%1 is the held keys, such as Meta or Ctrl+Alt", "While %1 is held, tasks show the keys that switch to them.", TaskEntryShortcuts.heldModifiersName)
                        }
                    }
                }

                // Letter Jump: its own global shortcut, Meta+J by default,
                // changed in System Settings with the others.
                ConfigPanel {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    RowLayout {
                        Kirigami.Heading {
                            level: 4
                            type: Kirigami.Heading.Type.Primary
                            text: Wrappers.i18nc("Name of the mode: a letter shown on every task switches to it", "Letter Jump")
                        }
                        ConfigHint {
                            info: Wrappers.i18n("A mode for switching to any window from the keyboard.\nTurned on by pressing the configured shortcut (Meta+J by default).\nPressing the matching key (shown in the hints on the task buttons) switches to the window.\nLeft on timeout or with Esc.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: letterJumpCheck
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: actionsPage.cfg_iconOnly === 1
                            text: Wrappers.i18nc("Turns a keyboard mode on", "Enable")
                            checked: actionsPage.cfg_keyboardHints
                            onToggled: actionsPage.cfg_keyboardHints = checked
                        }
                        ConfigHint {
                            target: letterJumpCheck
                            reason: Wrappers.i18n("Only in the icons-only mode.")
                        }
                        Button {
                            icon.name: "configure-shortcuts"
                            text: TaskEntryShortcuts.letterJumpKey > 0
                                ? TaskEntryShortcuts.sequenceName(TaskEntryShortcuts.letterJumpKey)
                                : Wrappers.i18nc("@action:button opens the global shortcuts in System Settings", "Shortcuts…")
                            onClicked: KCM.KCMLauncher.openSystemSettings("kcm_keys", TaskEntryShortcuts.componentName)
                        }
                    }
                    // Off: only Esc, the shortcut again or a click elsewhere
                    // ends the mode.
                    RowLayout {
                        Layout.fillWidth: true
                        enabled: letterJumpCheck.enabled && letterJumpCheck.checked
                        CheckBox {
                            id: letterJumpTimeoutCheck
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18nc("Letter Jump: how long the letters stay without a key pressed", "Timeout:")
                            checked: actionsPage.cfg_letterJumpTimeoutEnabled
                            onToggled: actionsPage.cfg_letterJumpTimeoutEnabled = checked
                        }
                        SpinBox {
                            enabled: letterJumpTimeoutCheck.checked
                            from: 1
                            to: 30
                            value: actionsPage.cfg_letterJumpTimeout
                            onValueModified: actionsPage.cfg_letterJumpTimeout = value
                        }
                        Label {
                            text: Wrappers.i18nc("Seconds, after a number", "s")
                        }
                        ResetButton {
                            page: actionsPage
                            key: "letterJumpTimeout"
                            suffix: " " + Wrappers.i18nc("Seconds, after a number", "s")
                        }
                    }
                    // Registered without a key: Meta+J was taken.
                    Kirigami.InlineMessage {
                        Layout.fillWidth: true
                        visible: letterJumpCheck.enabled && letterJumpCheck.checked && Plasmoid.configuration.keyboardHints && TaskEntryShortcuts.letterJumpKey === 0
                        type: Kirigami.MessageType.Warning
                        text: TaskEntryShortcuts.letterJumpKeyOwner !== ""
                            ? Wrappers.i18nc("%1 is what has the key, such as Dolphin", "Meta+J is taken by %1. Set a shortcut for Letter Jump in System Settings.", TaskEntryShortcuts.letterJumpKeyOwner)
                            : Wrappers.i18n("Letter Jump has no shortcut. Set one in System Settings.")
                    }
                }
            }
        }
    }
}
