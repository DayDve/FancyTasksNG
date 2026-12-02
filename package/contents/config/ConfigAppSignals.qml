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
                WrapRow {
                    id: dotMode
                    enabled: signalsPage.cfg_showAppSignals && (signalsPage.cfg_showBadges || signalsPage.cfg_indicateAudioStreams)
                    Label {
                        text: Wrappers.i18n("Show signal badges as dots:")
                    }
                    ComboBox {
                        id: badgeDotMode
                        model: [
                            Wrappers.i18nc("Show badges as dots", "Never"),
                            Wrappers.i18nc("Show badges as dots", "Always"),
                            Wrappers.i18nc("Show badges as dots", "When smaller than")
                        ]
                        currentIndex: signalsPage.cfg_badgeDotMode
                        onActivated: (index) => signalsPage.cfg_badgeDotMode = index
                    }
                    RowLayout {
                        // Kept together when the row wraps.
                        spacing: Kirigami.Units.smallSpacing
                        PxSpinBox {
                            enabled: badgeDotMode.currentIndex === 2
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
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Size:")
                }
                Slider {
                    id: audioSize
                    from: 50
                    to: 150
                    stepSize: 10
                    value: signalsPage.cfg_audioBadgeSize
                    onMoved: signalsPage.cfg_audioBadgeSize = value
                }
                Label {
                    text: Wrappers.i18nc("Percent", "%1%", audioSize.value)
                }
                ResetButton {
                    page: signalsPage
                    key: "audioBadgeSize"
                    suffix: "%"
                }
                ConfigHint {
                    info: Wrappers.i18n("Relative to the notification count.")
                }
            }
            WrapRow {
                Label {
                    text: Wrappers.i18n("Color:")
                }
                RowLayout {
                    // Kept together when the row wraps.
                    spacing: Kirigami.Units.smallSpacing
                    ComboBox {
                        id: audioColorMode
                        model: [
                            Wrappers.i18n("Adaptive (theme color)"),
                            Wrappers.i18n("System accent color"),
                            Wrappers.i18n("Custom color")
                        ]
                        currentIndex: signalsPage.cfg_audioBadgeColorMode
                        onActivated: (index) => signalsPage.cfg_audioBadgeColorMode = index
                    }
                    ConfigColorButton {
                        enabled: audioColorMode.currentIndex === 2
                        Layout.maximumHeight: audioColorMode.height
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
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: progressOpacity
                    enabled: progressTab.progressOn
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Opacity:")
                    }
                    Slider {
                        from: 10
                        to: 100
                        stepSize: 5
                        value: signalsPage.cfg_indicatorProgressOpacity
                        onMoved: signalsPage.cfg_indicatorProgressOpacity = value
                    }
                    ResetButton {
                        page: signalsPage
                        key: "indicatorProgressOpacity"
                        valueShown: false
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
