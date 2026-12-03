/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Layouts

import "../ui/code/singletones"

// Task list: which tasks are shown, how they're grouped and in what order,
// in the order TasksModel applies them.
ConfigPage {
    id: listPage
    fullTitle: Wrappers.i18n("Task List")
    description: Wrappers.i18nc("A settings section's description", "Settings for filtering, sorting and grouping the tasks.")

    ConfigTabbedPage {
        cfg_page: listPage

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
                checked: listPage.cfg_showOnlyCurrentScreen
                onToggled: listPage.cfg_showOnlyCurrentScreen = checked
            }
            CheckBox {
                id: showOnlyCurrentDesktop
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("From current desktop")
                checked: listPage.cfg_showOnlyCurrentDesktop
                onToggled: listPage.cfg_showOnlyCurrentDesktop = checked
            }
            CheckBox {
                id: showOnlyCurrentActivity
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("From current activity")
                checked: listPage.cfg_showOnlyCurrentActivity
                onToggled: listPage.cfg_showOnlyCurrentActivity = checked
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: reverseFilters
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: showOnlyCurrentScreen.checked || showOnlyCurrentDesktop.checked || showOnlyCurrentActivity.checked
                    text: Wrappers.i18n("Invert selected filters")
                    checked: listPage.cfg_reverseFilters
                    onToggled: listPage.cfg_reverseFilters = checked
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
                checked: listPage.cfg_minimizedFilter === 0
                ButtonGroup.group: minimizedFilterGroup
                onToggled: if (checked) listPage.cfg_minimizedFilter = 0
            }
            RadioButton {
                text: Wrappers.i18n("Only minimized")
                checked: listPage.cfg_minimizedFilter === 1
                ButtonGroup.group: minimizedFilterGroup
                onToggled: if (checked) listPage.cfg_minimizedFilter = 1
            }
            RadioButton {
                text: Wrappers.i18n("Only not minimized")
                checked: listPage.cfg_minimizedFilter === 2
                ButtonGroup.group: minimizedFilterGroup
                onToggled: if (checked) listPage.cfg_minimizedFilter = 2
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
                checked: listPage.cfg_groupingStrategy === 0
                onToggled: if (checked) listPage.cfg_groupingStrategy = 0
            }
            RadioButton {
                text: Wrappers.i18n("Place windows of one application side-by-side")
                checked: listPage.cfg_groupingStrategy === 1 && !listPage.cfg_groupPopups
                onToggled: {
                    if (checked) {
                        listPage.cfg_groupingStrategy = 1;
                        listPage.cfg_groupPopups = false;
                    }
                }
            }
            RadioButton {
                text: Wrappers.i18n("Combine into one button by application name")
                checked: listPage.cfg_groupingStrategy === 1 && listPage.cfg_groupPopups
                onToggled: {
                    if (checked) {
                        listPage.cfg_groupingStrategy = 1;
                        listPage.cfg_groupPopups = true;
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
                    enabled: listPage.cfg_iconOnly === 0 && listPage.cfg_groupingStrategy === 1 && listPage.cfg_groupPopups
                    text: Wrappers.i18n("Show window count")
                    checked: listPage.cfg_groupWindowCount
                    onToggled: listPage.cfg_groupWindowCount = checked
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
                currentIndex: Math.max(0, listPage.cfg_sortingStrategy - 1)
                onActivated: (index) => listPage.cfg_sortingStrategy = index === 0 ? (keepLaunchersSeparate.checked ? 0 : 1) : index + 1
            }

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: keepLaunchersSeparate
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: listPage.cfg_sortingStrategy <= 1
                    text: Wrappers.i18n("Keep launchers separate")
                    checked: listPage.cfg_sortingStrategy === 0
                    onToggled: listPage.cfg_sortingStrategy = checked ? 0 : 1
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
