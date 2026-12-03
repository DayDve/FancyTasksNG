/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

import "../ui/code/singletones"

// Task tooltips: on top, the tooltip itself; below, its window thumbnails
// and its media controls, each on a panel. All of it needs tooltips on.
ConfigPage {
    id: tooltipsPage
    fullTitle: Wrappers.i18n("Task Tooltips")
    description: Wrappers.i18nc("A settings section's description", "Settings for the tooltips of the task buttons.")


    ConfigTabbedPage {
        cfg_page: tooltipsPage

        header: Kirigami.FormLayout {
            CheckBox {
                id: enableToolTips
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show tooltips when hovering over task buttons")
                checked: tooltipsPage.cfg_enableToolTips
                onToggled: tooltipsPage.cfg_enableToolTips = checked
            }
            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    id: hideLauncherToolTips
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: enableToolTips.checked
                    text: Wrappers.i18n("Not for pinned apps that aren't running")
                    checked: tooltipsPage.cfg_hideLauncherToolTips
                    onToggled: tooltipsPage.cfg_hideLauncherToolTips = checked
                }
                ConfigHint {
                    target: hideLauncherToolTips
                    info: Wrappers.i18n("The tooltip of a pinned app that isn't running has only its name and description.")
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: enableToolTips.checked
                    text: Wrappers.i18n("Hide other windows when hovering over a window in the tooltip")
                    checked: tooltipsPage.cfg_highlightWindows
                    onToggled: tooltipsPage.cfg_highlightWindows = checked
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    id: keepClickTooltipsOpen
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: enableToolTips.checked
                    text: Wrappers.i18n("Keep previews open after clicking a task button")
                    checked: tooltipsPage.cfg_keepClickTooltipsOpen
                    onToggled: tooltipsPage.cfg_keepClickTooltipsOpen = checked
                }
                ConfigHint {
                    target: keepClickTooltipsOpen
                    info: Wrappers.i18n("Click outside the preview, select a window, or click the task button again to close it.")
                }
            }
        }

        ConfigTab {
            available: tooltipsPage.cfg_enableToolTips
            unavailableReason: Wrappers.i18n("Tooltips are turned off.")
            // Two panels: the window thumbnails and the media controls.
            framed: false
            wideMode: true

            GridLayout {
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 58
                Layout.maximumWidth: Kirigami.Units.gridUnit * 58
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
                        text: Wrappers.i18nc("Tooltips: their group of options", "Window thumbnails")
                    }
                    CheckBox {
                        id: showToolTips
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18nc("Window thumbnails in tooltips: turns them on", "Enable")
                        checked: tooltipsPage.cfg_showToolTips
                        onToggled: tooltipsPage.cfg_showToolTips = checked
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        WrapRow {
                            id: aspectRatio
                            enabled: showToolTips.checked
                            Label {
                                text: Wrappers.i18nc("Window thumbnails in tooltips", "Aspect ratio:")
                            }
                            RadioButton {
                                text: Wrappers.i18n("Match screen aspect ratio")
                                checked: !tooltipsPage.cfg_tooltipMatchWindowAspectRatio
                                onToggled: if (checked) tooltipsPage.cfg_tooltipMatchWindowAspectRatio = false
                            }
                            RadioButton {
                                text: Wrappers.i18n("Match window aspect ratio")
                                checked: tooltipsPage.cfg_tooltipMatchWindowAspectRatio
                                onToggled: if (checked) tooltipsPage.cfg_tooltipMatchWindowAspectRatio = true
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        RowLayout {
                            Layout.fillWidth: true
                            enabled: showToolTips.checked
                            spacing: Kirigami.Units.smallSpacing
                            Label {
                                text: Wrappers.i18nc("Window thumbnails in tooltips", "Height:")
                            }
                            PercentControl {
                                page: tooltipsPage
                                key: "tooltipThumbnailScale"
                                from: 50
                                to: 300
                                stepSize: 10
                            }
                        }
                    }
                }

                ConfigPanel {
                    Layout.alignment: Qt.AlignTop
                    Layout.preferredWidth: 1
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18nc("Tooltips: their group of options", "Media controls")
                    }
                    CheckBox {
                        id: showMediaControls
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18nc("Media controls in tooltips: turns them on", "Enable")
                        checked: tooltipsPage.cfg_showMediaControls
                        onToggled: tooltipsPage.cfg_showMediaControls = checked
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        // -1 follows the audio indicator on buttons, which these were
                        // tied to before.
                        CheckBox {
                            id: volumeControls
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: showMediaControls.checked
                            text: Wrappers.i18n("Show volume controls")
                            checked: tooltipsPage.cfg_tooltipVolumeControls < 0 ? tooltipsPage.cfg_indicateAudioStreams : tooltipsPage.cfg_tooltipVolumeControls === 1
                            onToggled: tooltipsPage.cfg_tooltipVolumeControls = checked ? 1 : 0
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        ColumnLayout {
                            id: mediaControlsLocation
                            enabled: showMediaControls.checked && showToolTips.checked
                            spacing: Kirigami.Units.smallSpacing
                            Label {
                                text: Wrappers.i18nc("Media controls in tooltips: where they are", "Location:")
                            }
                            RadioButton {
                                Layout.leftMargin: Kirigami.Units.gridUnit
                                text: Wrappers.i18n("On thumbnails (Overlay)")
                                checked: tooltipsPage.cfg_mediaControlsLocation === 0
                                onToggled: if (checked) tooltipsPage.cfg_mediaControlsLocation = 0
                            }
                            RadioButton {
                                Layout.leftMargin: Kirigami.Units.gridUnit
                                text: Wrappers.i18n("Under thumbnails")
                                checked: tooltipsPage.cfg_mediaControlsLocation === 1
                                onToggled: if (checked) tooltipsPage.cfg_mediaControlsLocation = 1
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Item { implicitWidth: Kirigami.Units.gridUnit }
                        CheckBox {
                            id: groupMediaControls
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: showMediaControls.checked
                            text: Wrappers.i18nc("Media controls: shown in the tooltip of a group of windows too", "Also in group tooltips")
                            // 0: one panel below the windows, 1: hidden.
                            checked: tooltipsPage.cfg_groupMediaControls === 0
                            onToggled: tooltipsPage.cfg_groupMediaControls = checked ? 0 : 1
                        }
                        ConfigHint {
                            target: groupMediaControls
                            info: Wrappers.i18n("Some apps, such as web browsers, don't report which window plays the audio. For them, the playback controls are shown once for the whole group.")
                        }
                    }
                }
            }
        }
    }
}
