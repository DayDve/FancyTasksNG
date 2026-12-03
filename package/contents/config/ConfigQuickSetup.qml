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
import "../ui/code/tools.js" as TaskTools

// Quick setup: the most used options, each also in its own section, laid
// out like System Settings' Quick Settings. The dialog hands every page the
// current values when it opens and saves only the page that's open, so the
// copies don't get in each other's way.
ConfigPage {
    id: quickPage
    fullTitle: Wrappers.i18n("Quick Setup")
    description: Wrappers.i18nc("A settings section's description", "The main settings of the widget on one page.")

    readonly property bool iconsOnly: quickPage.cfg_iconOnly === 1
    readonly property bool onPanel: quickPage.plasmoidLocation !== PlasmaCore.Types.Floating

    // The window indicator cards are presets: picking one sets the look,
    // not just the style. It counts as picked while its style is on.
    // The window indicator presets (TaskTools.indicatorPreset), with the
    // indicators on.
    function indicatorOverrides(index: int): var {
        const preset = TaskTools.indicatorPreset(index);
        const overrides = { cfg_indicatorsEnabled: true };
        for (const key in preset)
            overrides["cfg_" + key] = preset[key];
        return overrides;
    }
    readonly property int indicatorPreset: {
        const values = {};
        for (const key of TaskTools.indicatorPresetKeys)
            values[key] = quickPage["cfg_" + key];
        return TaskTools.matchIndicatorPreset(values);
    }
    function applyPreset(preset: var): void {
        for (const key in preset)
            quickPage[key] = preset[key];
    }

    ConfigTabbedPage {
        cfg_page: quickPage
        showPreview: false
        // Each group of options has a panel of its own.
        framed: false

        ConfigTab {
            // The panels in the middle of the page, not in the column of a
            // form's fields.
            wideMode: true

            ConfigPanel {
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Layout.maximumWidth: Kirigami.Units.gridUnit * 40
                Layout.alignment: Qt.AlignHCenter
                // --- Task buttons ---
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18n("Display")
                }
                WrapRow {
                    PreviewCard {
                        implicitWidth: Kirigami.Units.gridUnit * 13
                        cfgPage: quickPage
                        overrides: ({ cfg_iconOnly: 1 })
                        text: Wrappers.i18n("Show icons only")
                        checked: quickPage.cfg_iconOnly === 1
                        onClicked: quickPage.cfg_iconOnly = 1
                    }
                    PreviewCard {
                        implicitWidth: Kirigami.Units.gridUnit * 13
                        cfgPage: quickPage
                        overrides: ({ cfg_iconOnly: 0 })
                        text: Wrappers.i18n("Classic panel")
                        checked: quickPage.cfg_iconOnly === 0
                        onClicked: quickPage.cfg_iconOnly = 0
                    }
                }

                Item { height: Kirigami.Units.smallSpacing }

                WrapRow {
                    Label {
                        text: Wrappers.i18n("Icon size:")
                    }
                    // A short slider: it's one option among many here.
                    IconSizeControl {
                        page: quickPage
                        sliderWidth: Kirigami.Units.gridUnit * 10
                    }
                }
                WrapRow {
                    RowLayout {
                        CheckBox {
                            id: taskHoverEffect
                            enabled: quickPage.iconsOnly
                            text: Wrappers.i18n("Zoom the icon under the cursor")
                            checked: quickPage.cfg_taskHoverEffect
                            onToggled: quickPage.cfg_taskHoverEffect = checked
                        }
                        ConfigHint {
                            target: taskHoverEffect
                            reason: Wrappers.i18n("Only in the icons-only mode.")
                        }
                    }
                    RowLayout {
                        CheckBox {
                            id: fill
                            enabled: quickPage.onPanel
                            text: Wrappers.i18n("Fill free space on panel")
                            checked: quickPage.cfg_fill
                            onToggled: quickPage.cfg_fill = checked
                        }
                        ConfigHint {
                            target: fill
                            reason: Wrappers.i18n("Only when the widget is on a panel.")
                        }
                    }
                    // As on Windows 11: the buttons in the middle of the panel
                    // (Task Layout › Placement › Alignment).
                    RowLayout {
                        CheckBox {
                            id: centerIcons
                            enabled: fill.enabled && fill.checked && quickPage.iconsOnly
                            text: Wrappers.i18n("Center the icons on the panel")
                            checked: quickPage.cfg_fillAlignment === 1
                            onToggled: quickPage.cfg_fillAlignment = checked ? 1 : 0
                        }
                        ConfigHint {
                            target: centerIcons
                            reason: !fill.enabled ? Wrappers.i18n("Only when the widget is on a panel.")
                                : !quickPage.iconsOnly ? Wrappers.i18n("Only in the icons-only mode.") : ""
                        }
                    }
                    RowLayout {
                        CheckBox {
                            id: useBorders
                            text: Wrappers.i18n("Show the button border from the Plasma theme")
                            checked: quickPage.cfg_useBorders
                            onToggled: quickPage.cfg_useBorders = checked
                        }
                        ConfigHint {
                            target: useBorders
                            info: Wrappers.i18n("How the border looks is up to the Plasma theme.")
                        }
                    }
                }
                WrapRow {
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigLayout.qml"
                        icon.name: "distribute-horizontal-x"
                        text: Wrappers.i18n("Task Layout")
                    }
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigTaskStyle.qml"
                        icon.name: "preferences-desktop-color"
                        text: Wrappers.i18n("Task Styling")
                    }
                }
            }

            // --- Signals, grouping and tooltips: side by side as many as
            // fit, the rest below ---
            GridLayout {
                id: smallPanels
                Kirigami.FormData.isSection: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Layout.fillWidth: true
                Layout.maximumWidth: Kirigami.Units.gridUnit * 40
                Layout.alignment: Qt.AlignHCenter
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.largeSpacing
                columns: {
                    let widest = 0;
                    for (const panel of smallPanels.children)
                        widest = Math.max(widest, panel.implicitWidth);
                    const fit = Math.floor((smallPanels.width + columnSpacing) / (widest + columnSpacing));
                    return Math.max(1, Math.min(smallPanels.children.length, fit));
                }

                ConfigPanel {
                    Layout.alignment: Qt.AlignTop
                    Layout.fillHeight: true
                    Layout.preferredWidth: implicitWidth
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18n("App Signals")
                    }
                    RowLayout {
                        CheckBox {
                            text: Wrappers.i18nc("App signals: turns them all on", "Enable")
                            checked: quickPage.cfg_showAppSignals
                            onToggled: quickPage.cfg_showAppSignals = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Audio, notifications and progress on task buttons")
                        }
                    }
                    // The link to the section sits at the bottom of the panel.
                    Item { Layout.fillHeight: true }
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigAppSignals.qml"
                        icon.name: "preferences-desktop-notification-bell"
                        text: Wrappers.i18n("App Signals")
                    }
                }

                ConfigPanel {
                    Layout.alignment: Qt.AlignTop
                    Layout.fillHeight: true
                    Layout.preferredWidth: implicitWidth
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18n("Grouping of tasks")
                    }
                    ButtonGroup {
                        id: groupingGroup
                    }
                    RadioButton {
                        ButtonGroup.group: groupingGroup
                        text: Wrappers.i18nc("State", "Disabled")
                        checked: quickPage.cfg_groupingStrategy === 0
                        onToggled: if (checked) quickPage.cfg_groupingStrategy = 0
                    }
                    RadioButton {
                        ButtonGroup.group: groupingGroup
                        text: Wrappers.i18n("Windows side by side")
                        checked: quickPage.cfg_groupingStrategy === 1 && !quickPage.cfg_groupPopups
                        onToggled: {
                            if (checked) {
                                quickPage.cfg_groupingStrategy = 1;
                                quickPage.cfg_groupPopups = false;
                            }
                        }
                    }
                    RadioButton {
                        ButtonGroup.group: groupingGroup
                        text: Wrappers.i18n("Combined into one button")
                        checked: quickPage.cfg_groupingStrategy === 1 && quickPage.cfg_groupPopups
                        onToggled: {
                            if (checked) {
                                quickPage.cfg_groupingStrategy = 1;
                                quickPage.cfg_groupPopups = true;
                            }
                        }
                    }
                    // The link to the section sits at the bottom of the panel.
                    Item { Layout.fillHeight: true }
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigLayout.qml"
                        tab: 3
                        icon.name: "object-group"
                        text: Wrappers.i18n("Grouping")
                    }
                }

                // One choice for enableToolTips and showToolTips.
                ConfigPanel {
                    Layout.alignment: Qt.AlignTop
                    Layout.fillHeight: true
                    Layout.preferredWidth: implicitWidth
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18nc("Quick Setup group", "Tooltips")
                    }
                    ButtonGroup {
                        id: tooltipsGroup
                    }
                    // A choice of the thumbnails only: the tooltips stay on
                    // either way. With them off in Task Tooltips, neither.
                    RadioButton {
                        ButtonGroup.group: tooltipsGroup
                        text: Wrappers.i18n("With window thumbnails")
                        checked: quickPage.cfg_enableToolTips && quickPage.cfg_showToolTips
                        onToggled: {
                            if (checked) {
                                quickPage.cfg_enableToolTips = true;
                                quickPage.cfg_showToolTips = true;
                            }
                        }
                    }
                    RadioButton {
                        ButtonGroup.group: tooltipsGroup
                        text: Wrappers.i18n("Without window thumbnails")
                        checked: quickPage.cfg_enableToolTips && !quickPage.cfg_showToolTips
                        onToggled: {
                            if (checked) {
                                quickPage.cfg_enableToolTips = true;
                                quickPage.cfg_showToolTips = false;
                            }
                        }
                    }
                    // The link to the section sits at the bottom of the panel.
                    Item { Layout.fillHeight: true }
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigTooltips.qml"
                        icon.name: "help-hint"
                        text: Wrappers.i18nc("Quick Setup group", "Tooltips")
                    }
                }
            }

            ConfigPanel {
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Layout.maximumWidth: Kirigami.Units.gridUnit * 40
                Layout.alignment: Qt.AlignHCenter
                // --- Indicators and signals ---
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18n("Window Indicators")
                }
                WrapRow {
                    // The presets of Window Indicators › Look; with other
                    // sizes none of them is checked.
                    Repeater {
                        model: [
                            Wrappers.i18nc("Window indicator preset", "Line"),
                            Wrappers.i18nc("Window indicator preset", "Dashes"),
                            Wrappers.i18nc("Window indicator preset", "Dots")
                        ]
                        PreviewCard {
                            required property string modelData
                            required property int index
                            cfgPage: quickPage
                            classicTasks: 1
                            // A highlighted classic button hides its indicator.
                            buttonBackground: quickPage.cfg_iconOnly === 1
                            overrides: quickPage.indicatorOverrides(index)
                            text: modelData
                            checked: quickPage.cfg_indicatorsEnabled && quickPage.indicatorPreset === index
                            onClicked: quickPage.applyPreset(quickPage.indicatorOverrides(index))
                        }
                    }
                    PreviewCard {
                        cfgPage: quickPage
                        classicTasks: 1
                        // A highlighted classic button hides its indicator.
                        buttonBackground: quickPage.cfg_iconOnly === 1
                        overrides: ({ cfg_indicatorsEnabled: false })
                        text: Wrappers.i18nc("No window indicators", "None")
                        checked: !quickPage.cfg_indicatorsEnabled
                        onClicked: quickPage.cfg_indicatorsEnabled = false
                    }
                }
                WrapRow {
                    RowLayout {
                        CheckBox {
                            id: groupIconEnabled
                            enabled: quickPage.cfg_groupingStrategy === 1 && quickPage.cfg_groupPopups
                            text: Wrappers.i18n("Group overlay from the Plasma theme")
                            checked: quickPage.cfg_groupIconEnabled
                            onToggled: quickPage.cfg_groupIconEnabled = checked
                        }
                        ConfigHint {
                            target: groupIconEnabled
                            info: Wrappers.i18n("A \"+\" sign from the Plasma theme on a group button, as in the standard task manager.")
                            reason: Wrappers.i18n("Only when the windows of an application are combined into one button.")
                        }
                    }
                }
                SectionLink {
                    cfgPage: quickPage
                    section: "ConfigWindowIndicators.qml"
                    icon.name: "preferences-desktop-navigation"
                    text: Wrappers.i18n("Window Indicators")
                }
            }

            // --- Mouse and keyboard, side by side and of one height; one
            // under the other in a narrow window ---
            GridLayout {
                Kirigami.FormData.isSection: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Layout.fillWidth: true
                Layout.maximumWidth: Kirigami.Units.gridUnit * 40
                Layout.alignment: Qt.AlignHCenter
                // Side by side only when both fit at their own width.
                columns: children.length > 1 && width >= children[0].implicitWidth + children[1].implicitWidth + columnSpacing ? 2 : 1
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.largeSpacing

                ConfigPanel {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18n("Mouse")
                    }
                    // The middle button's action is "Closes window or group",
                    // or else the default, "Opens a new window".
                    // The text wraps: the panel is half the page wide. A
                    // checkbox's own text doesn't, so it's a label beside it
                    // that toggles it too.
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: quickMiddleClose
                            Layout.alignment: Qt.AlignTop
                            checked: quickPage.cfg_middleClickAction === 1
                            onToggled: quickPage.cfg_middleClickAction = checked ? 1 : quickPage.cfg_middleClickActionDefault
                            Accessible.name: quickMiddleCloseLabel.text
                        }
                        Label {
                            id: quickMiddleCloseLabel
                            Layout.fillWidth: true
                            // Its width when it wraps, not of the one line:
                            // the panels decide from it whether they fit
                            // side by side.
                            Layout.preferredWidth: Math.min(implicitWidth, Kirigami.Units.gridUnit * 12)
                            wrapMode: Text.Wrap
                            text: Wrappers.i18n("Close a task with a middle click")
                            TapHandler {
                                onTapped: {
                                    quickMiddleClose.toggle();
                                    quickMiddleClose.toggled();
                                }
                            }
                        }
                    }
                    // The animations are played in the icons-only mode.
                    // Under its checkbox, the label over the pictures: the
                    // panel is half the page wide.
                    ColumnLayout {
                        visible: quickMiddleClose.checked && quickPage.cfg_iconOnly === 1
                        Layout.leftMargin: Kirigami.Units.gridUnit
                        Label {
                            text: Wrappers.i18n("Closing animation")
                        }
                        AnimationCards {
                            choices: [
                                { text: Wrappers.i18nc("No animation", "None"), effect: "" },
                                { text: Wrappers.i18nc("Animation", "Smoke"), effect: "smoke" },
                                { text: Wrappers.i18nc("Animation", "Shatter"), effect: "shatter" }
                            ]
                            currentIndex: quickPage.cfg_closeAnimation
                            onActivated: (index) => quickPage.cfg_closeAnimation = index
                        }
                    }
                    Item { Layout.fillHeight: true }
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigTaskActions.qml"
                        tab: 0
                        icon.name: "input-mouse"
                        text: Wrappers.i18n("Mouse Actions")
                    }
                }

                ConfigPanel {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18n("Keyboard")
                    }
                    // The picture follows the switch; it isn't a choice itself.
                    PreviewCard {
                        implicitWidth: Kirigami.Units.gridUnit * 13
                        cfgPage: quickPage
                        letterHints: quickPage.cfg_keyboardHints && quickPage.cfg_iconOnly === 1
                        hoverEnabled: false
                        focusPolicy: Qt.NoFocus
                        Accessible.ignored: true
                    }
                    RowLayout {
                        CheckBox {
                            id: quickLetterJump
                            enabled: quickPage.cfg_iconOnly === 1
                            text: Wrappers.i18nc("Name of the mode: a letter shown on every task switches to it", "Letter Jump")
                            checked: quickPage.cfg_keyboardHints
                            onToggled: quickPage.cfg_keyboardHints = checked
                        }
                        ConfigHint {
                            target: quickLetterJump
                            reason: Wrappers.i18n("Only in the icons-only mode.")
                            info: Wrappers.i18n("A mode for switching to any window from the keyboard.\nTurned on by pressing the configured shortcut (Meta+J by default).\nPressing the matching key (shown in the hints on the task buttons) switches to the window.\nLeft on timeout or with Esc.")
                        }
                    }
                    Item { Layout.fillHeight: true }
                    SectionLink {
                        cfgPage: quickPage
                        section: "ConfigTaskActions.qml"
                        tab: 1
                        icon.name: "input-keyboard"
                        text: Wrappers.i18n("Keyboard Actions")
                    }
                }
            }
        }
    }
}
