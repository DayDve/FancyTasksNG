/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore

import "../ui/code/singletones"

// Task layout: what a button holds, how big it and its icon are and where
// the icon sits, where the buttons go on the panel, in how many rows; which
// windows get a button, how they're grouped and in what order (the last
// three tabs in the order TasksModel applies them).
ConfigPage {
    id: layoutPage
    fullTitle: Wrappers.i18n("Task Layout")
    description: Wrappers.i18nc("A settings section's description", "Settings for the size and placement of the task buttons, and for filtering, grouping and sorting the tasks.")

    readonly property bool plasmoidVertical: layoutPage.plasmoidFormFactor === PlasmaCore.Types.Vertical
    readonly property bool onPanel: layoutPage.plasmoidLocation !== PlasmaCore.Types.Floating
    // Button width and title options apply to buttons with titles in a row.
    readonly property bool classicRow: layoutPage.cfg_iconOnly === 0 && !layoutPage.plasmoidVertical
    readonly property string classicRowReason: layoutPage.cfg_iconOnly === 1 ? Wrappers.i18n("Only in the classic panel mode.")
        : Wrappers.i18n("Not available on a vertical panel.")

    ConfigTabbedPage {
        cfg_page: layoutPage

        ConfigTab {
            title: Wrappers.i18n("Buttons")
            iconName: "view-list-text"

            Label {
                text: Wrappers.i18n("Display:")
            }
            // Icons only first: the widget's main mode, as on Quick Setup.
            ChoiceRow {
                choices: [Wrappers.i18n("Show icons only"), Wrappers.i18n("Classic panel")]
                currentIndex: layoutPage.cfg_iconOnly === 1 ? 0 : 1
                onActivated: (index) => layoutPage.cfg_iconOnly = index === 0 ? 1 : 0
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                Label {
                    id: buttonWidthLabel
                    enabled: layoutPage.classicRow
                    text: Wrappers.i18n("Button width (px):")
                }
                ConfigHint {
                    target: buttonWidthLabel
                    reason: layoutPage.classicRowReason
                }
            }
            WrapRow {
                enabled: layoutPage.classicRow
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18nc("Button width", "maximum:")
                    }
                    SpinBox {
                        from: 40
                        to: 1000
                        value: layoutPage.cfg_maxButtonLength
                        onValueModified: layoutPage.cfg_maxButtonLength = value
                    }
                    ResetButton {
                        page: layoutPage
                        key: "maxButtonLength"
                    }
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        enabled: fitButtonToText.checked
                        text: Wrappers.i18nc("Button width", "minimum:")
                    }
                    SpinBox {
                        enabled: fitButtonToText.checked
                        from: 40
                        to: 1000
                        value: layoutPage.cfg_minFitButtonLength
                        onValueModified: layoutPage.cfg_minFitButtonLength = value
                    }
                    ResetButton {
                        page: layoutPage
                        key: "minFitButtonLength"
                    }
                }
            }
            CheckBox {
                id: fitButtonToText
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                enabled: layoutPage.classicRow
                text: Wrappers.i18n("Fit to the title")
                checked: layoutPage.cfg_fitButtonToText
                onToggled: layoutPage.cfg_fitButtonToText = checked
            }

            Item { height: Kirigami.Units.largeSpacing }

            Label {
                text: Wrappers.i18n("Margins:")
            }
            WrapRow {
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18nc("Margins", "outer (px):")
                    }
                    SpinBox {
                        from: 0
                        to: 99
                        value: layoutPage.cfg_taskSpacingSize
                        onValueModified: layoutPage.cfg_taskSpacingSize = value
                    }
                    ResetButton {
                        page: layoutPage
                        key: "taskSpacingSize"
                    }
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18nc("Margins", "inner:")
                    }
                    ComboBox {
                        id: iconSpacing
                        enabled: !Kirigami.Settings.tabletMode
                        model: [Wrappers.i18n("Small"), Wrappers.i18n("Normal"), Wrappers.i18n("Large"), Wrappers.i18n("Huge")]
                        currentIndex: Kirigami.Settings.tabletMode ? 3 : layoutPage.cfg_iconSpacing
                        onActivated: (index) => layoutPage.cfg_iconSpacing = index
                    }
                    ConfigHint {
                        target: iconSpacing
                        info: Wrappers.i18n("Outer: the space between neighboring buttons. Inner: the padding inside a button around its icon and title, so it also sets the button size.")
                        reason: Wrappers.i18n("Set automatically in Touch mode")
                    }
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            Label {
                text: Wrappers.i18n("Icon size:")
            }
            ChoiceRow {
                choices: [Wrappers.i18n("Relative"), Wrappers.i18n("Absolute")]
                currentIndex: layoutPage.cfg_iconSizeOverride ? 1 : 0
                onActivated: (index) => layoutPage.cfg_iconSizeOverride = (index === 1)
            }

            IconSizeControl {
                Layout.fillWidth: true
                page: layoutPage
            }

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: iconScaleFromEdge
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    text: Wrappers.i18n("Scale icons from panel edge")
                    checked: layoutPage.cfg_iconScaleFromEdge
                    onToggled: layoutPage.cfg_iconScaleFromEdge = checked
                }
                ConfigHint {
                    info: Wrappers.i18n("When on, icons scale from the panel edge, not from their center. Automatic centering is then off; the icons are aligned with the \"Edge offset\" option.")
                }
            }
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                RowLayout {
                    id: iconEdgeOffset
                    enabled: iconScaleFromEdge.checked
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Edge offset (px):")
                    }
                    SpinBox {
                        from: 0
                        to: 15
                        stepSize: 1
                        value: layoutPage.cfg_iconEdgeOffset
                        onValueModified: layoutPage.cfg_iconEdgeOffset = value
                    }
                    ResetButton {
                        page: layoutPage
                        key: "iconEdgeOffset"
                    }
                }
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Placement")
            iconName: "align-horizontal-center"

            // Mirrors the whole row, so it starts from the other edge.
            Label {
                text: Wrappers.i18n("New tasks appear:")
            }
            ButtonGroup {
                id: reverseModeGroup
            }
            RadioButton {
                checked: !layoutPage.cfg_reverseMode
                text: layoutPage.plasmoidVertical ? Wrappers.i18n("On the bottom")
                    : (LayoutMirroring.enabled ? Wrappers.i18n("To the left") : Wrappers.i18n("To the right"))
                ButtonGroup.group: reverseModeGroup
                onToggled: if (checked) layoutPage.cfg_reverseMode = false
            }
            RadioButton {
                checked: layoutPage.cfg_reverseMode
                text: layoutPage.plasmoidVertical ? Wrappers.i18n("On the top")
                    : (LayoutMirroring.enabled ? Wrappers.i18n("To the right") : Wrappers.i18n("To the left"))
                ButtonGroup.group: reverseModeGroup
                onToggled: if (checked) layoutPage.cfg_reverseMode = true
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: fill
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: layoutPage.onPanel
                    text: Wrappers.i18n("Fill free space on panel")
                    checked: layoutPage.cfg_fill
                    onToggled: layoutPage.cfg_fill = checked
                }
                ConfigHint {
                    target: fill
                    reason: Wrappers.i18n("Only when the widget is on a panel.")
                }
            }

            RowLayout {
                Item { implicitWidth: Kirigami.Units.gridUnit }
                // As on Windows 11: the buttons in the middle of the panel.
                CheckBox {
                    id: fillAlignment
                    enabled: fill.enabled && fill.checked && layoutPage.cfg_iconOnly === 1
                    text: Wrappers.i18n("Center the icons on the panel")
                    checked: layoutPage.cfg_fillAlignment === 1
                    onToggled: layoutPage.cfg_fillAlignment = checked ? 1 : 0
                }
                ConfigHint {
                    target: fillAlignment
                    reason: !fill.enabled ? Wrappers.i18n("Only when the widget is on a panel.")
                        : layoutPage.cfg_iconOnly !== 1 ? Wrappers.i18n("Only in the icons-only mode.") : ""
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            // Like the stock task manager: on a thick panel the buttons can
            // stack in rows (columns on a vertical panel).
            Label {
                text: layoutPage.plasmoidVertical ? Wrappers.i18n("Buttons in several columns:") : Wrappers.i18n("Buttons in several rows:")
            }
            ChoiceRow {
                id: stripesMode
                choices: [Wrappers.i18n("Never"), Wrappers.i18n("When short of space"), Wrappers.i18n("Always")]
                currentIndex: layoutPage.cfg_maxStripes <= 1 ? 0 : (layoutPage.cfg_forceStripes ? 2 : 1)
                onActivated: (index) => {
                    layoutPage.cfg_maxStripes = index === 0 ? 1 : Math.max(2, layoutPage.cfg_maxStripes);
                    layoutPage.cfg_forceStripes = index === 2;
                }
            }
            WrapRow {
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        enabled: stripesMode.currentIndex > 0
                        text: Wrappers.i18nc("Rows or columns", "at most")
                    }
                    SpinBox {
                        enabled: stripesMode.currentIndex > 0
                        from: 2
                        value: Math.max(2, layoutPage.cfg_maxStripes)
                        onValueModified: layoutPage.cfg_maxStripes = value
                    }
                    ResetButton {
                        page: layoutPage
                        key: "maxStripes"
                    }
                    ConfigHint {
                        info: layoutPage.plasmoidVertical
                            ? Wrappers.i18n("When on, task buttons on a wide vertical panel are placed in several columns. The number of columns is limited by the panel width and the \"at most\" value.")
                            : Wrappers.i18n("When on, task buttons on a thick panel are placed in several rows. The number of rows is limited by the panel thickness and the \"at most\" value.")
                    }
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            Label {
                enabled: !layoutPage.onPanel
                text: Wrappers.i18n("On the desktop:")
            }
            // Off a panel the widget has no screen edge; this picks the one
            // it acts as if it were on (indicators, popups).
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: overridePlasmaButtonDirection
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: !layoutPage.onPanel
                    text: Wrappers.i18n("Behave as a panel:")
                    checked: layoutPage.cfg_overridePlasmaButtonDirection
                    onToggled: layoutPage.cfg_overridePlasmaButtonDirection = checked
                }
                ComboBox {
                    enabled: overridePlasmaButtonDirection.enabled && overridePlasmaButtonDirection.checked
                    model: [
                        Wrappers.i18n("Top"),
                        Wrappers.i18n("Bottom"),
                        Wrappers.i18n("Left"),
                        Wrappers.i18n("Right")
                    ]
                    currentIndex: layoutPage.cfg_plasmaButtonDirection
                    onActivated: (index) => layoutPage.cfg_plasmaButtonDirection = index
                }
                ConfigHint {
                    target: overridePlasmaButtonDirection
                    reason: Wrappers.i18n("Only when the widget is on the desktop, not on a panel.")
                }
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Filters")
            iconName: "view-filter"

            Label {
                text: Wrappers.i18n("Show only tasks:")
            }
            CheckBox {
                id: showOnlyCurrentScreen
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("From current screen")
                checked: layoutPage.cfg_showOnlyCurrentScreen
                onToggled: layoutPage.cfg_showOnlyCurrentScreen = checked
            }
            CheckBox {
                id: showOnlyCurrentDesktop
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("From current desktop")
                checked: layoutPage.cfg_showOnlyCurrentDesktop
                onToggled: layoutPage.cfg_showOnlyCurrentDesktop = checked
            }
            CheckBox {
                id: showOnlyCurrentActivity
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("From current activity")
                checked: layoutPage.cfg_showOnlyCurrentActivity
                onToggled: layoutPage.cfg_showOnlyCurrentActivity = checked
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: reverseFilters
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: showOnlyCurrentScreen.checked || showOnlyCurrentDesktop.checked || showOnlyCurrentActivity.checked
                    text: Wrappers.i18n("Invert selected filters")
                    checked: layoutPage.cfg_reverseFilters
                    onToggled: layoutPage.cfg_reverseFilters = checked
                }
                ConfigHint {
                    target: reverseFilters
                    info: Wrappers.i18n("Hide matching tasks instead of showing them.")
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            ButtonGroup {
                id: minimizedFilterGroup
            }
            RadioButton {
                text: Wrappers.i18n("In any state")
                checked: layoutPage.cfg_minimizedFilter === 0
                ButtonGroup.group: minimizedFilterGroup
                onToggled: if (checked) layoutPage.cfg_minimizedFilter = 0
            }
            RadioButton {
                text: Wrappers.i18n("Only minimized")
                checked: layoutPage.cfg_minimizedFilter === 1
                ButtonGroup.group: minimizedFilterGroup
                onToggled: if (checked) layoutPage.cfg_minimizedFilter = 1
            }
            RadioButton {
                text: Wrappers.i18n("Only not minimized")
                checked: layoutPage.cfg_minimizedFilter === 2
                ButtonGroup.group: minimizedFilterGroup
                onToggled: if (checked) layoutPage.cfg_minimizedFilter = 2
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Grouping")
            iconName: "object-group"

            Label {
                text: Wrappers.i18n("Grouping of tasks:")
            }
            RadioButton {
                text: Wrappers.i18nc("State", "Disabled")
                checked: layoutPage.cfg_groupingStrategy === 0
                onToggled: if (checked) layoutPage.cfg_groupingStrategy = 0
            }
            RadioButton {
                text: Wrappers.i18n("Place windows of one application side-by-side")
                checked: layoutPage.cfg_groupingStrategy === 1 && !layoutPage.cfg_groupPopups
                onToggled: {
                    if (checked) {
                        layoutPage.cfg_groupingStrategy = 1;
                        layoutPage.cfg_groupPopups = false;
                    }
                }
            }
            RadioButton {
                text: Wrappers.i18n("Combine into one button by application name")
                checked: layoutPage.cfg_groupingStrategy === 1 && layoutPage.cfg_groupPopups
                onToggled: {
                    if (checked) {
                        layoutPage.cfg_groupingStrategy = 1;
                        layoutPage.cfg_groupPopups = true;
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: groupWindowCount
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    Layout.leftMargin: Kirigami.Units.gridUnit
                    enabled: layoutPage.cfg_iconOnly === 0 && layoutPage.cfg_groupingStrategy === 1 && layoutPage.cfg_groupPopups
                    text: Wrappers.i18n("Show window count")
                    checked: layoutPage.cfg_groupWindowCount
                    onToggled: layoutPage.cfg_groupWindowCount = checked
                }
                ConfigHint {
                    target: groupWindowCount
                    info: Wrappers.i18n("The number of windows in brackets at the right edge of a group's button. The title is shortened before it.")
                    reason: Wrappers.i18n("Only in the classic mode, with windows combined into one button.")
                }
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Sorting")
            iconName: "view-sort"

            Label {
                text: Wrappers.i18n("Sort tasks:")
            }
            // Shown like Plasma's own Task Manager: "Do not sort" (0) and
            // "Manually" (1) are both manual ordering, told apart by "Keep
            // launchers separate", so the combo starts at 1 and the checkbox
            // picks between 0 and 1.
            ComboBox {
                // As wide as its longest item at most.
                Layout.maximumWidth: Math.ceil(implicitWidth)
                Layout.fillWidth: true
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                Layout.minimumWidth: Kirigami.Units.gridUnit * 6
                model: [Wrappers.i18n("Manually"), Wrappers.i18n("Alphabetically"), Wrappers.i18n("By desktop"), Wrappers.i18n("By activity"), Wrappers.i18n("By horizontal window position")]
                currentIndex: Math.max(0, layoutPage.cfg_sortingStrategy - 1)
                onActivated: (index) => layoutPage.cfg_sortingStrategy = index === 0 ? (keepLaunchersSeparate.checked ? 0 : 1) : index + 1
            }

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: keepLaunchersSeparate
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: layoutPage.cfg_sortingStrategy <= 1
                    text: Wrappers.i18n("Keep launchers separate")
                    checked: layoutPage.cfg_sortingStrategy === 0
                    onToggled: layoutPage.cfg_sortingStrategy = checked ? 0 : 1
                }
                ConfigHint {
                    target: keepLaunchersSeparate
                    info: Wrappers.i18n("Pinned apps always come first")
                    reason: Wrappers.i18n("Only for manual sorting.")
                }
            }
        }
    }
}
