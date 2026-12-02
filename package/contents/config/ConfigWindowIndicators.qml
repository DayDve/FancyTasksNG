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

// Window indicators: Fancy Tasks NG's own indicators, plus the two marks the
// Plasma theme draws. Any combination of the three is valid.
ConfigPage {
    id: indicatorsPage
    fullTitle: Wrappers.i18n("Window Indicators")
    description: Wrappers.i18nc("A settings section's description", "Settings for the indicators of open windows on the task buttons.")

    readonly property bool isLineStyle: indicatorsPage.cfg_indicatorStyle === 0
    readonly property string offReason: Wrappers.i18n("Fancy Tasks NG indicators are turned off.")


    ConfigTabbedPage {
        cfg_page: indicatorsPage

        header: Kirigami.FormLayout {
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Fancy Tasks NG indicators")
                checked: indicatorsPage.cfg_indicatorsEnabled
                onToggled: indicatorsPage.cfg_indicatorsEnabled = checked
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: useBorders
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    text: Wrappers.i18n("Use Plasma borders")
                    checked: indicatorsPage.cfg_useBorders
                    onToggled: indicatorsPage.cfg_useBorders = checked
                }
                ConfigHint {
                    target: useBorders
                    info: Wrappers.i18n("Task buttons are drawn with the borders from the Plasma theme. In Breeze it's a stripe along the panel edge; in other themes it may look different.")
                }
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: groupIconEnabled
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: indicatorsPage.cfg_groupingStrategy === 1 && indicatorsPage.cfg_groupPopups
                    text: Wrappers.i18n("Group overlay from the Plasma theme")
                    checked: indicatorsPage.cfg_groupIconEnabled
                    onToggled: indicatorsPage.cfg_groupIconEnabled = checked
                }
                ConfigHint {
                    target: groupIconEnabled
                    info: Wrappers.i18n("A \"+\" sign from the Plasma theme on a group button, as in the standard task manager.")
                    reason: Wrappers.i18n("Only when the windows of an application are combined into one button.")
                }
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Look")
            iconName: "games-config-theme"
            available: indicatorsPage.cfg_indicatorsEnabled
            unavailableReason: indicatorsPage.offReason

            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Animate indicators")
                checked: indicatorsPage.cfg_indicatorsAnimated
                onToggled: indicatorsPage.cfg_indicatorsAnimated = checked
            }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Style:")
                }
                ComboBox {
                    Layout.fillWidth: true
                    model: [Wrappers.i18n("Line"), Wrappers.i18n("Dashes")]
                    currentIndex: indicatorsPage.cfg_indicatorStyle
                    onActivated: (index) => indicatorsPage.cfg_indicatorStyle = index
                }
            }

            CheckBox {
                id: indicatorOverride
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Override indicator location")
                checked: indicatorsPage.cfg_indicatorOverride
                onToggled: indicatorsPage.cfg_indicatorOverride = checked
            }
            RowLayout {
                ComboBox {
                    id: indicatorLocation
                    Layout.fillWidth: true
                    enabled: indicatorOverride.checked
                    model: [
                        Wrappers.i18n("Bottom"),
                        Wrappers.i18n("Left"),
                        Wrappers.i18n("Right"),
                        Wrappers.i18n("Top")
                    ]
                    currentIndex: indicatorsPage.cfg_indicatorLocation
                    onActivated: (index) => indicatorsPage.cfg_indicatorLocation = index
                }
            }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Edge offset:")
                }
                PxSpinBox {
                    from: 0
                    to: 32
                    value: indicatorsPage.cfg_indicatorEdgeOffset
                    onValueModified: indicatorsPage.cfg_indicatorEdgeOffset = value
                }
                ResetButton {
                    page: indicatorsPage
                    key: "indicatorEdgeOffset"
                    suffix: " px"
                }
            }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Roundness:")
                }
                SpinBox {
                    from: 0
                    to: 100
                    value: indicatorsPage.cfg_indicatorRadius
                    onValueModified: indicatorsPage.cfg_indicatorRadius = value
                }
                Label {
                    text: "%"
                }
                ResetButton {
                    page: indicatorsPage
                    key: "indicatorRadius"
                    suffix: "%"
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Max segments:")
                }
                SpinBox {
                    from: 1
                    to: 99
                    value: indicatorsPage.cfg_indicatorMaxLimit
                    onValueModified: indicatorsPage.cfg_indicatorMaxLimit = value
                }
                ResetButton {
                    page: indicatorsPage
                    key: "indicatorMaxLimit"
                }
            }
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show '+' on overflow")
                checked: indicatorsPage.cfg_indicatorShowPlus
                onToggled: indicatorsPage.cfg_indicatorShowPlus = checked
            }
        }

        ConfigTab {
            id: sizeTab
            title: Wrappers.i18n("Size")
            iconName: "transform-scale"
            available: indicatorsPage.cfg_indicatorsEnabled
            unavailableReason: indicatorsPage.offReason

            WrapRow {
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Thickness:")
                    }
                    PxSpinBox {
                        from: 1
                        to: 32
                        value: indicatorsPage.cfg_indicatorSize
                        onValueModified: indicatorsPage.cfg_indicatorSize = value
                    }
                    ResetButton {
                        page: indicatorsPage
                        key: "indicatorSize"
                        suffix: " px"
                    }
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Segment length:")
                    }
                    PxSpinBox {
                        from: 1
                        to: 500
                        value: indicatorsPage.cfg_indicatorLength
                        onValueModified: indicatorsPage.cfg_indicatorLength = value
                    }
                    ResetButton {
                        page: indicatorsPage
                        key: "indicatorLength"
                        suffix: " px"
                    }
                }
            }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: indicatorShrink
                    enabled: indicatorsPage.isLineStyle
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Side padding:")
                    }
                    PxSpinBox {
                        from: 0
                        to: 200
                        value: indicatorsPage.cfg_indicatorShrink
                        onValueModified: indicatorsPage.cfg_indicatorShrink = value
                    }
                    ResetButton {
                        page: indicatorsPage
                        key: "indicatorShrink"
                        suffix: " px"
                    }
                }
                ConfigHint {
                    target: indicatorShrink
                    reason: Wrappers.i18n("Only for the Line style.")
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            CheckBox {
                id: indicatorResize
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Resize the indicator when its window is active or hovered")
                checked: indicatorsPage.cfg_indicatorResize
                onToggled: indicatorsPage.cfg_indicatorResize = checked
            }


            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                WrapRow {
                    id: activeSize
                    enabled: indicatorResize.checked
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Label {
                            text: Wrappers.i18n("Thickness:")
                        }
                        PxSpinBox {
                            from: 1
                            to: 32
                            value: indicatorsPage.cfg_indicatorActiveSize
                            onValueModified: indicatorsPage.cfg_indicatorActiveSize = value
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorActiveSize"
                            suffix: " px"
                        }
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Label {
                            text: Wrappers.i18n("Length:")
                        }
                        PxSpinBox {
                            from: 1
                            to: 500
                            value: indicatorsPage.cfg_indicatorActiveLength
                            onValueModified: indicatorsPage.cfg_indicatorActiveLength = value
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorActiveLength"
                            suffix: " px"
                        }
                    }
                }
            }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                RowLayout {
                    id: indicatorAlignment
                    enabled: indicatorResize.checked
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Segment alignment:")
                    }
                    ComboBox {
                        model: {
                            const isVertical = indicatorsPage.cfg_indicatorOverride
                                ? (indicatorsPage.cfg_indicatorLocation === 1 || indicatorsPage.cfg_indicatorLocation === 2)
                                : (indicatorsPage.plasmoidLocation === PlasmaCore.Types.LeftEdge || indicatorsPage.plasmoidLocation === PlasmaCore.Types.RightEdge);
                            return isVertical
                                ? [Wrappers.i18n("Align Left"), Wrappers.i18n("Align Center"), Wrappers.i18n("Align Right")]
                                : [Wrappers.i18n("Align Top"), Wrappers.i18n("Align Center"), Wrappers.i18n("Align Bottom")];
                        }
                        currentIndex: indicatorsPage.cfg_indicatorAlignment
                        onActivated: (index) => indicatorsPage.cfg_indicatorAlignment = index
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    id: indicatorHoverSeparate
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: indicatorResize.checked
                    text: Wrappers.i18n("Separate settings for hovered indicators")
                    checked: indicatorsPage.cfg_indicatorHoverSeparate
                    onToggled: indicatorsPage.cfg_indicatorHoverSeparate = checked
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit * 2 }
                WrapRow {
                    id: hoverSize
                    enabled: indicatorHoverSeparate.enabled && indicatorHoverSeparate.checked
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Label {
                            text: Wrappers.i18n("Thickness:")
                        }
                        PxSpinBox {
                            from: 1
                            to: 32
                            value: indicatorsPage.cfg_indicatorHoverSize
                            onValueModified: indicatorsPage.cfg_indicatorHoverSize = value
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorHoverSize"
                            suffix: " px"
                        }
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Label {
                            text: Wrappers.i18n("Length:")
                        }
                        PxSpinBox {
                            from: 1
                            to: 500
                            value: indicatorsPage.cfg_indicatorHoverLength
                            onValueModified: indicatorsPage.cfg_indicatorHoverLength = value
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorHoverLength"
                            suffix: " px"
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Item { implicitWidth: Kirigami.Units.gridUnit }
                CheckBox {
                    id: indicatorGroupSeparate
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: indicatorResize.checked
                    text: Wrappers.i18n("Separate settings for group indicators")
                    checked: indicatorsPage.cfg_indicatorGroupSeparate
                    onToggled: indicatorsPage.cfg_indicatorGroupSeparate = checked
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit * 2 }
                WrapRow {
                    id: groupSize
                    enabled: indicatorGroupSeparate.enabled && indicatorGroupSeparate.checked
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Label {
                            text: Wrappers.i18n("Thickness:")
                        }
                        PxSpinBox {
                            from: 1
                            to: 32
                            value: indicatorsPage.cfg_indicatorGroupSize
                            onValueModified: indicatorsPage.cfg_indicatorGroupSize = value
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorGroupSize"
                            suffix: " px"
                        }
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Label {
                            text: Wrappers.i18n("Length:")
                        }
                        PxSpinBox {
                            from: 1
                            to: 500
                            value: indicatorsPage.cfg_indicatorGroupLength
                            onValueModified: indicatorsPage.cfg_indicatorGroupLength = value
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorGroupLength"
                            suffix: " px"
                        }
                    }
                }
            }
        }

        ConfigTab {
            id: colorTab
            title: Wrappers.i18n("Color")
            iconName: "color-management"
            available: indicatorsPage.cfg_indicatorsEnabled
            unavailableReason: indicatorsPage.offReason

            Label {
                text: Wrappers.i18n("Colors:")
            }
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Layout.fillWidth: true
                ComboBox {
                    id: indicatorColorCombo
                    Layout.fillWidth: true
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 6
                    model: [
                        Wrappers.i18n("Use plasma accent color"),
                        Wrappers.i18n("Use dominant icon color"),
                        Wrappers.i18n("Custom color")
                    ]
                    currentIndex: indicatorsPage.cfg_indicatorAccentColor ? 0 : (indicatorsPage.cfg_indicatorDominantColor ? 1 : 2)
                    onActivated: (index) => {
                        indicatorsPage.cfg_indicatorAccentColor = index === 0;
                        indicatorsPage.cfg_indicatorDominantColor = index === 1;
                    }
                }
                ConfigColorButton {
                    enabled: indicatorColorCombo.currentIndex === 2
                    Layout.maximumHeight: indicatorColorCombo.height
                    value: indicatorsPage.cfg_indicatorCustomColor
                    onEdited: (picked) => indicatorsPage.cfg_indicatorCustomColor = picked
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Highlight active window in group")
                checked: indicatorsPage.cfg_indicatorHighlightActive
                onToggled: indicatorsPage.cfg_indicatorHighlightActive = checked
            }
            CheckBox {
                id: indicatorDimInactive
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Dim inactive indicators")
                checked: indicatorsPage.cfg_indicatorDimInactive
                onToggled: indicatorsPage.cfg_indicatorDimInactive = checked
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                WrapRow {
                    id: inactiveOpacity
                    enabled: indicatorDimInactive.checked
                    Label {
                        text: Wrappers.i18n("Inactive indicator opacity:")
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        SpinBox {
                            from: 0
                            to: 100
                            stepSize: 5
                            value: indicatorsPage.cfg_indicatorInactiveOpacity
                            onValueModified: indicatorsPage.cfg_indicatorInactiveOpacity = value
                        }
                        Label {
                            text: "%"
                        }
                        ResetButton {
                            page: indicatorsPage
                            key: "indicatorInactiveOpacity"
                            suffix: "%"
                        }
                    }
                }
            }
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Desaturate when minimized")
                checked: indicatorsPage.cfg_indicatorDesaturate
                onToggled: indicatorsPage.cfg_indicatorDesaturate = checked
            }
        }
    }
}
