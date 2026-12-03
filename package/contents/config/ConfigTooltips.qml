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

// Task tooltips: the tooltip itself, its window thumbnails and its media
// controls. Everything below the switch on top needs tooltips on.
ConfigPage {
    id: tooltipsPage
    fullTitle: Wrappers.i18n("Task Tooltips")
    description: Wrappers.i18nc("A settings section's description", "Settings for the tooltips of the task buttons.")


    ConfigTabbedPage {
        cfg_page: tooltipsPage

        header: Kirigami.FormLayout {
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show tooltips when hovering over task buttons")
                checked: tooltipsPage.cfg_enableToolTips
                onToggled: tooltipsPage.cfg_enableToolTips = checked
            }
        }

        ConfigTab {
            available: tooltipsPage.cfg_enableToolTips
            unavailableReason: Wrappers.i18n("Tooltips are turned off.")

            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Not for pinned apps that aren't running")
                checked: tooltipsPage.cfg_hideLauncherToolTips
                onToggled: tooltipsPage.cfg_hideLauncherToolTips = checked
            }
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Hide other windows when hovering over a window in the tooltip")
                checked: tooltipsPage.cfg_highlightWindows
                onToggled: tooltipsPage.cfg_highlightWindows = checked
            }

            Item { height: Kirigami.Units.largeSpacing }

            Label {
                text: Wrappers.i18n("Window thumbnails:")
            }
            CheckBox {
                id: showToolTips
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show window thumbnails in tooltips")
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
                        text: Wrappers.i18n("Thumbnail aspect ratio:")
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
                        text: Wrappers.i18n("Thumbnail height:")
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

            Item { height: Kirigami.Units.largeSpacing }

            Label {
                text: Wrappers.i18n("Media controls:")
            }
            CheckBox {
                id: showMediaControls
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show media controls")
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
                WrapRow {
                    id: mediaControlsLocation
                    enabled: showMediaControls.checked && showToolTips.checked
                    Label {
                        text: Wrappers.i18n("Media controls location:")
                    }
                    RadioButton {
                        text: Wrappers.i18n("On thumbnails (Overlay)")
                        checked: tooltipsPage.cfg_mediaControlsLocation === 0
                        onToggled: if (checked) tooltipsPage.cfg_mediaControlsLocation = 0
                    }
                    RadioButton {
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
                    text: Wrappers.i18n("Show media controls in group tooltips")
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
