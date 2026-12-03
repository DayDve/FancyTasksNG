/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Layouts

import "../ui" as FancyUI
import "../ui/code/singletones"

// Context menu: what a task's menu and the widget's own menu show.
ConfigPage {
    id: menuPage
    fullTitle: Wrappers.i18n("Context Menu")
    description: Wrappers.i18nc("A settings section's description", "Settings for the context menus of the tasks and of the widget.")

    ConfigTabbedPage {
        cfg_page: menuPage
        // Nothing here changes the task buttons.
        showPreview: false

        ConfigTab {
            title: Wrappers.i18n("Task Menu")
            iconName: "application-menu"
            // Two panels: the items of the menu as it opens, and those it
            // gets with Shift held.
            framed: false
            wideMode: true

            GridLayout {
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
                    Layout.alignment: Qt.AlignTop
                    Layout.preferredWidth: 1
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18nc("Items of a task's menu", "Main")
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("App actions")
                            checked: menuPage.cfg_menuAppActions
                            onToggled: menuPage.cfg_menuAppActions = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Actions listed in the app's .desktop file, such as New Private Window in a browser or Compose Message in a mail client.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Places")
                            checked: menuPage.cfg_menuPlaces
                            onToggled: menuPage.cfg_menuPlaces = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("A Places submenu with the places from Dolphin's Places panel: Home, Downloads, Trash, added folders. Only in Dolphin's menu.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Recent files and folders")
                            checked: menuPage.cfg_menuRecentFiles
                            onToggled: menuPage.cfg_menuRecentFiles = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Recent Documents and Recent Folders: what was opened with the app in the current activity, as Plasma records it. Forget Recent Files clears the list.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: showBrowserHistory
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Browsing history")
                            checked: menuPage.cfg_showBrowserHistory
                            onToggled: menuPage.cfg_showBrowserHistory = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Recent Pages: the latest pages from the browser's history, with their icons. Firefox, Chrome, Chromium, Brave, Vivaldi, Edge and Opera, including Flatpak and Snap versions.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        WrapRow {
                            id: browserHistoryLimit
                            enabled: showBrowserHistory.checked
                            Label {
                                text: Wrappers.i18n("Number of browser history items:")
                            }
                            RowLayout {
                                spacing: Kirigami.Units.smallSpacing
                                SpinBox {
                                    from: 1
                                    to: 50
                                    value: menuPage.cfg_browserHistoryLimit
                                    onValueModified: menuPage.cfg_browserHistoryLimit = value
                                }
                                ResetButton {
                                    page: menuPage
                                    key: "browserHistoryLimit"
                                }
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Media controls")
                            checked: menuPage.cfg_menuMediaControls
                            onToggled: menuPage.cfg_menuMediaControls = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Previous Track, Play/Pause, Next Track and Stop, for media players (MPRIS). Quit and Restore of such players stay in the menu.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18nc("Context menu item to show", "Mute")
                            checked: menuPage.cfg_menuMute
                            onToggled: menuPage.cfg_menuMute = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("With an audio stream open")
                        }
                    }
                    CheckBox {
                        id: moveToDesktop
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18nc("Context menu item to show", "Move to Desktop")
                        checked: menuPage.cfg_menuMoveToDesktop
                        onToggled: menuPage.cfg_menuMoveToDesktop = checked
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: moveToDesktop.checked
                            text: Wrappers.i18n("Hide with only one virtual desktop")
                            checked: menuPage.cfg_hideMoveToDesktopMenuWithOneDesktop
                            onToggled: menuPage.cfg_hideMoveToDesktopMenuWithOneDesktop = checked
                        }
                    }
                }

                ConfigPanel {
                    Layout.alignment: Qt.AlignTop
                    Layout.preferredWidth: 1
                    RowLayout {
                        Kirigami.Heading {
                            level: 4
                            type: Kirigami.Heading.Type.Primary
                            text: Wrappers.i18nc("Items of a task's menu added with Shift", "Extended")
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Appears with Shift held")
                        }
                    }
                    CheckBox {
                        id: shiftItems
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18nc("Extended items of a task's menu: turns them on", "Enable")
                        checked: menuPage.cfg_menuShiftItems
                        onToggled: menuPage.cfg_menuShiftItems = checked
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            id: shiftForceQuit
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: shiftItems.checked
                            text: Wrappers.i18n("Force Quit")
                            checked: menuPage.cfg_menuShiftForceQuit
                            onToggled: menuPage.cfg_menuShiftForceQuit = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Kills the process without asking. Unsaved data is lost.")
                        }
                    }
                    // How its icon goes away: only with Force Quit on, greyed out with
                    // it; played in the icons-only mode.
                    RowLayout {
                        Layout.fillWidth: true
                        visible: shiftForceQuit.checked && menuPage.cfg_iconOnly === 1
                        enabled: shiftItems.checked
                        Item { implicitWidth: Kirigami.Units.gridUnit * 2 }
                        WrapRow {
                            Label {
                                text: Wrappers.i18n("Animation:")
                            }
                            AnimationCards {
                                choices: [
                                    { text: Wrappers.i18nc("No animation", "None"), effect: "" },
                                    { text: Wrappers.i18nc("Animation", "Burn"), effect: "burn" },
                                    { text: Wrappers.i18nc("Animation", "Blaze"), effect: "blaze" }
                                ]
                                currentIndex: menuPage.cfg_forceQuitAnimation
                                onActivated: (index) => menuPage.cfg_forceQuitAnimation = index
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: shiftItems.checked
                            text: Wrappers.i18n("Restart")
                            checked: menuPage.cfg_menuShiftRestart
                            onToggled: menuPage.cfg_menuShiftRestart = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Closes the app and starts it again once it has quit.")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: shiftItems.checked
                            text: Wrappers.i18nc("Context menu item to show", "Copy")
                            checked: menuPage.cfg_menuShiftCopy
                            onToggled: menuPage.cfg_menuShiftCopy = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Copy various details about the running app")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: shiftItems.checked
                            text: Wrappers.i18n("Edit Application…")
                            checked: menuPage.cfg_menuShiftEditApp
                            onToggled: menuPage.cfg_menuShiftEditApp = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Opens the app's properties in the KDE Menu Editor")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: shiftItems.checked
                            text: Wrappers.i18n("Change Icon…")
                            checked: menuPage.cfg_menuShiftChangeIcon
                            onToggled: menuPage.cfg_menuShiftChangeIcon = checked
                        }
                        ConfigHint {
                            info: Wrappers.i18n("Only in this widget")
                        }
                    }
                }
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Widget Menu")
            iconName: "configure"

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: systemMonitorItem
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: systemMonitor.installed
                    text: Wrappers.i18n("System Monitor")
                    checked: menuPage.cfg_systemMonitorMenuItem
                    onToggled: menuPage.cfg_systemMonitorMenuItem = checked
                }
                ConfigHint {
                    target: systemMonitorItem
                    reason: Wrappers.i18n("System Monitor isn't installed.")
                    info: Wrappers.i18n("In the menu on a right-click off the task buttons.")
                }
                FancyUI.InstalledApp {
                    id: systemMonitor
                    desktopId: "org.kde.plasma-systemmonitor.desktop"
                }
            }
        }
    }
}
