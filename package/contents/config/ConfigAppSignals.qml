/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

import "../ui/code/singletones"

// App signals: what an app reports on its task button (the audio mark, the
// notification count, progress) and a window asking for attention.
ConfigPage {
    id: signalsPage
    fullTitle: Wrappers.i18n("App Signals")
    description: Wrappers.i18nc("A settings section's description", "Settings for showing notifications, audio playback, operation progress and attention requests on the task buttons.")

    readonly property string offReason: Wrappers.i18n("App signals are turned off.")


    ConfigTabbedPage {
        cfg_page: signalsPage

        header: Kirigami.FormLayout {
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    text: Wrappers.i18n("Enable app signals")
                    checked: signalsPage.cfg_showAppSignals
                    onToggled: signalsPage.cfg_showAppSignals = checked
                }
                ConfigHint {
                    info: Wrappers.i18n("Audio, notifications and progress on task buttons")
                }
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: indicateAudioStreams
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: signalsPage.cfg_showAppSignals
                    text: Wrappers.i18n("Mark applications playing audio")
                    checked: signalsPage.cfg_indicateAudioStreams
                    onToggled: signalsPage.cfg_indicateAudioStreams = checked
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                ButtonGroup { id: badgeDotGroup }
                WrapRow {
                    id: dotMode
                    enabled: signalsPage.cfg_showAppSignals && (signalsPage.cfg_showBadges || signalsPage.cfg_indicateAudioStreams)
                    Label {
                        text: Wrappers.i18n("Show signal badges as dots:")
                    }
                    RadioButton {
                        ButtonGroup.group: badgeDotGroup
                        text: Wrappers.i18nc("Show badges as dots", "Never")
                        checked: signalsPage.cfg_badgeDotMode === 0
                        onToggled: if (checked) signalsPage.cfg_badgeDotMode = 0
                    }
                    // The size right by its choice.
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        RadioButton {
                            id: badgeDotSmaller
                            ButtonGroup.group: badgeDotGroup
                            text: Wrappers.i18nc("Show badges as dots", "When smaller than")
                            checked: signalsPage.cfg_badgeDotMode === 2
                            onToggled: if (checked) signalsPage.cfg_badgeDotMode = 2
                        }
                        PxSpinBox {
                            enabled: badgeDotSmaller.checked
                            from: 4
                            to: 64
                            value: signalsPage.cfg_badgeDotThreshold
                            onValueModified: signalsPage.cfg_badgeDotThreshold = value
                        }
                        ResetButton {
                            page: signalsPage
                            key: "badgeDotThreshold"
                            suffix: " px"
                        }
                    }
                    RadioButton {
                        ButtonGroup.group: badgeDotGroup
                        text: Wrappers.i18nc("Show badges as dots", "Always")
                        checked: signalsPage.cfg_badgeDotMode === 1
                        onToggled: if (checked) signalsPage.cfg_badgeDotMode = 1
                    }
                }
            }
            // Where the count and the audio mark sit on a button: by the
            // panel's edge, or each in a corner picked here.
            RowLayout {
                Layout.fillWidth: true
                enabled: dotMode.enabled
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Badge position:")
                }
                CheckBox {
                    id: badgeAutoPosition
                    text: Wrappers.i18nc("Badge position", "Automatic")
                    checked: signalsPage.cfg_badgeAutoPosition
                    onToggled: signalsPage.cfg_badgeAutoPosition = checked
                }
                ConfigHint {
                    target: badgeAutoPosition
                    info: Wrappers.i18n("By the button's side away from the screen edge.")
                }
            }
            RowLayout {
                enabled: dotMode.enabled && !badgeAutoPosition.checked
                spacing: Kirigami.Units.largeSpacing * 2
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CornerPicker {
                    text: Wrappers.i18nc("A badge: the notification count", "Count")
                    corner: signalsPage.cfg_badgeCountCorner
                    takenCorner: signalsPage.cfg_badgeAudioCorner
                    onPicked: (corner) => signalsPage.cfg_badgeCountCorner = corner
                }
                CornerPicker {
                    text: Wrappers.i18nc("A badge: the mark of an app playing audio", "Audio")
                    corner: signalsPage.cfg_badgeAudioCorner
                    takenCorner: signalsPage.cfg_badgeCountCorner
                    onPicked: (corner) => signalsPage.cfg_badgeAudioCorner = corner
                }
            }
        }

        ConfigTab {
            id: counterTab
            title: Wrappers.i18n("Counter")
            iconName: "notifications"
            available: signalsPage.cfg_showAppSignals
            unavailableReason: signalsPage.offReason

            CheckBox {
                id: showBadges
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show badges")
                checked: signalsPage.cfg_showBadges
                onToggled: signalsPage.cfg_showBadges = checked
            }

            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    id: badgeHighlightNew
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: showBadges.checked
                    text: Wrappers.i18n("Highlight new notifications")
                    checked: signalsPage.cfg_badgeHighlightNew
                    onToggled: signalsPage.cfg_badgeHighlightNew = checked
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    id: showBadgesOnLaunchers
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: showBadges.checked
                    text: Wrappers.i18n("Show badges on pinned application icons")
                    checked: signalsPage.cfg_showBadgesOnLaunchers
                    onToggled: signalsPage.cfg_showBadgesOnLaunchers = checked
                }
                ConfigHint {
                    target: showBadgesOnLaunchers
                    info: Wrappers.i18n("Show counters even when the application has no windows in the current view (e.g., minimized to tray or on another screen/desktop/activity).")
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                WrapRow {
                    id: badgeColor
                    enabled: showBadges.checked
                    Label {
                        text: Wrappers.i18n("Count background color:")
                    }
                    RowLayout {
                        // Kept together when the row wraps.
                        spacing: Kirigami.Units.smallSpacing
                        ComboBox {
                            id: badgeColorMode
                            // As wide as its longest item at most.
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            Layout.fillWidth: true
                            model: [
                                Wrappers.i18n("Adaptive (theme color)"),
                                Wrappers.i18n("Fixed red (Classic)"),
                                Wrappers.i18n("System accent color"),
                                Wrappers.i18n("Custom color")
                            ]
                            currentIndex: signalsPage.cfg_badgeColorMode
                            onActivated: (index) => signalsPage.cfg_badgeColorMode = index
                        }
                        ConfigColorButton {
                            enabled: badgeColorMode.currentIndex === 3
                            Layout.maximumHeight: badgeColorMode.height
                            value: signalsPage.cfg_badgeCustomColor
                            onEdited: (picked) => signalsPage.cfg_badgeCustomColor = picked
                        }
                    }
                }
            }
        }

        ConfigTab {
            id: audioTab
            title: Wrappers.i18n("Audio")
            iconName: "audio-volume-high"
            available: signalsPage.cfg_showAppSignals && signalsPage.cfg_indicateAudioStreams
            unavailableReason: signalsPage.cfg_showAppSignals ? Wrappers.i18n("Applications playing audio aren't marked.") : signalsPage.offReason

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Size:")
                }
                PercentControl {
                    page: signalsPage
                    key: "audioBadgeSize"
                    from: 50
                    to: 150
                    stepSize: 10
                }
                ConfigHint {
                    info: Wrappers.i18n("Relative to the notification count.")
                }
            }
            WrapRow {
                Label {
                    text: Wrappers.i18n("Color:")
                }
                ButtonGroup { id: audioColorGroup }
                RadioButton {
                    ButtonGroup.group: audioColorGroup
                    text: Wrappers.i18n("Adaptive (theme color)")
                    checked: signalsPage.cfg_audioBadgeColorMode === 0
                    onToggled: if (checked) signalsPage.cfg_audioBadgeColorMode = 0
                }
                RadioButton {
                    ButtonGroup.group: audioColorGroup
                    text: Wrappers.i18n("System accent color")
                    checked: signalsPage.cfg_audioBadgeColorMode === 1
                    onToggled: if (checked) signalsPage.cfg_audioBadgeColorMode = 1
                }
                // The own color's button right by its choice.
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    RadioButton {
                        id: audioCustomColor
                        ButtonGroup.group: audioColorGroup
                        text: Wrappers.i18n("Custom color")
                        checked: signalsPage.cfg_audioBadgeColorMode === 2
                        onToggled: if (checked) signalsPage.cfg_audioBadgeColorMode = 2
                    }
                    ConfigColorButton {
                        enabled: audioCustomColor.checked
                        Layout.maximumHeight: audioCustomColor.height
                        value: signalsPage.cfg_audioBadgeCustomColor
                        onEdited: (picked) => signalsPage.cfg_audioBadgeCustomColor = picked
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    text: Wrappers.i18n("Background")
                    checked: signalsPage.cfg_audioBadgeBackground
                    onToggled: signalsPage.cfg_audioBadgeBackground = checked
                }
                ConfigHint {
                    info: Wrappers.i18n("A round background, like the notification count's. Without it, the mark has a soft shadow.")
                }
            }
        }

        ConfigTab {
            id: progressTab
            title: Wrappers.i18n("Progress")
            iconName: "chronometer"
            available: signalsPage.cfg_showAppSignals
            unavailableReason: signalsPage.offReason

            Label {
                text: Wrappers.i18n("Style:")
            }
            ComboBox {
                id: indicatorProgressStyle
                model: [
                    Wrappers.i18nc("State", "Disabled"),
                    Wrappers.i18n("Fill (Left-Right)"),
                    Wrappers.i18n("Fill (Bottom-Top)"),
                    Wrappers.i18n("Strip (Top)"),
                    Wrappers.i18n("Strip (Bottom)"),
                    Wrappers.i18n("Strip (Left)"),
                    Wrappers.i18n("Strip (Right)"),
                    Wrappers.i18n("Ring around the count")
                ]
                currentIndex: signalsPage.cfg_indicatorProgressStyle
                onActivated: (index) => signalsPage.cfg_indicatorProgressStyle = index
            }

            readonly property bool progressOn: indicatorProgressStyle.currentIndex > 0

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: progressColor
                    enabled: progressTab.progressOn
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Progress color:")
                    }
                    ConfigColorButton {
                        value: signalsPage.cfg_indicatorProgressColor
                        onEdited: (picked) => signalsPage.cfg_indicatorProgressColor = picked
                    }
                }
            }
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: progressThickness
                    // Only strips have a thickness.
                    enabled: indicatorProgressStyle.currentIndex >= 3
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Thickness:")
                    }
                    Slider {
                        from: 1
                        to: 10
                        stepSize: 1
                        value: signalsPage.cfg_indicatorProgressThickness
                        onMoved: signalsPage.cfg_indicatorProgressThickness = value
                    }
                    ResetButton {
                        page: signalsPage
                        key: "indicatorProgressThickness"
                        valueShown: false
                    }
                }
                ConfigHint {
                    target: progressThickness
                    reason: progressTab.progressOn ? Wrappers.i18n("Only for the strip styles.") : ""
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: progressOpacity
                    Layout.fillWidth: true
                    enabled: progressTab.progressOn
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Opacity:")
                    }
                    PercentControl {
                        page: signalsPage
                        key: "indicatorProgressOpacity"
                        from: 10
                        stepSize: 5
                    }
                }
            }
        }

        // Not affected by "Enable app signals": it's the window's state, not
        // something the app draws on its button.
        ConfigTab {
            title: Wrappers.i18n("Attention request")
            iconName: "flag"

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: unhideOnAttention
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: signalsPage.plasmoidLocation !== PlasmaCore.Types.Floating
                    text: Wrappers.i18n("Unhide panel when a window wants attention")
                    checked: signalsPage.cfg_unhideOnAttention
                    onToggled: signalsPage.cfg_unhideOnAttention = checked
                }
                ConfigHint {
                    target: unhideOnAttention
                    reason: Wrappers.i18n("Only when the widget is on a panel.")
                }
            }
            // The button's look (its background and color, the icon's
            // animation) is under Task Styling › Main › Background, with the
            // other task states.
        }
    }
}
