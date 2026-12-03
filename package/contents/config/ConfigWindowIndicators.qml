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
import "../ui/code/tools.js" as TaskTools

// Window indicators: Fancy Tasks NG's own indicators, plus the two marks the
// Plasma theme draws. Any combination of the three is valid.
ConfigPage {
    id: indicatorsPage
    fullTitle: Wrappers.i18n("Window Indicators")
    description: Wrappers.i18nc("A settings section's description", "Settings for the indicators of open windows on the task buttons.")

    readonly property bool isLineStyle: indicatorsPage.cfg_indicatorActiveFill
    // The preset the settings make (TaskTools.indicatorPreset), 3 = custom.
    readonly property int indicatorPreset: TaskTools.matchIndicatorPreset(indicatorsPage.indicatorValues())
    function indicatorValues(): var {
        const values = {};
        for (const key of TaskTools.indicatorPresetKeys)
            values[key] = indicatorsPage["cfg_" + key];
        return values;
    }
    function presetOverrides(index: int): var {
        const preset = TaskTools.indicatorPreset(index);
        const overrides = { cfg_indicatorsEnabled: true };
        for (const key in preset)
            overrides["cfg_" + key] = preset[key];
        return overrides;
    }
    function applyIndicatorPreset(index: int): void {
        const preset = TaskTools.indicatorPreset(index);
        for (const key in preset)
            indicatorsPage["cfg_" + key] = preset[key];
    }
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

            // Ready-made looks: a card sets the sizes below; any other values
            // light up "Custom". The custom card shows the current look.
            WrapRow {
                Repeater {
                    model: [
                        Wrappers.i18nc("Window indicator preset", "Line"),
                        Wrappers.i18nc("Window indicator preset", "Dashes"),
                        Wrappers.i18nc("Window indicator preset", "Dots")
                    ]
                    PreviewCard {
                        required property string modelData
                        required property int index
                        cfgPage: indicatorsPage
                        classicTasks: 1
                        // A highlighted classic button hides its indicator.
                        buttonBackground: indicatorsPage.cfg_iconOnly === 1
                        overrides: indicatorsPage.presetOverrides(index)
                        text: modelData
                        checked: indicatorsPage.indicatorPreset === index
                        onClicked: indicatorsPage.applyIndicatorPreset(index)
                    }
                }
                PreviewCard {
                    cfgPage: indicatorsPage
                    classicTasks: 1
                    buttonBackground: indicatorsPage.cfg_iconOnly === 1
                    text: Wrappers.i18nc("Window indicator preset", "Custom")
                    checked: indicatorsPage.indicatorPreset === 3
                }
            }
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("The active window's indicator across the button")
                checked: indicatorsPage.cfg_indicatorActiveFill
                onToggled: indicatorsPage.cfg_indicatorActiveFill = checked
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
                    // As wide as its longest item at most.
                    Layout.maximumWidth: Math.ceil(implicitWidth)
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

            // Edge offset and roundness on one row; one under the other in a
            // narrow window.
            WrapRow {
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
                    PercentControl {
                        Layout.fillWidth: false
                        page: indicatorsPage
                        key: "indicatorRadius"
                    }
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: maxIndicators
                    // A line leaves room for three more.
                    enabled: !indicatorsPage.cfg_indicatorActiveFill
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Max indicators per button:")
                    }
                    SpinBox {
                        from: 1
                        to: 99
                        value: maxIndicators.enabled ? indicatorsPage.cfg_indicatorMaxLimit : 4
                        onValueModified: indicatorsPage.cfg_indicatorMaxLimit = value
                    }
                    ResetButton {
                        page: indicatorsPage
                        key: "indicatorMaxLimit"
                    }
                }
                ConfigHint {
                    target: maxIndicators
                    reason: Wrappers.i18n("With the active window's indicator across the button, always 4.")
                }
            }
            CheckBox {
                Layout.fillWidth: true
                Layout.maximumWidth: Math.ceil(implicitWidth)
                text: Wrappers.i18n("Show “+” when there are more windows")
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
                    reason: Wrappers.i18n("Only with the active window's indicator across the button.")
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
            // The own color's button right by its choice.
            ButtonGroup { id: indicatorColorGroup }
            WrapRow {
                id: indicatorColor
                readonly property int mode: indicatorsPage.cfg_indicatorAccentColor ? 0 : (indicatorsPage.cfg_indicatorDominantColor ? 1 : 2)
                function choose(index: int): void {
                    indicatorsPage.cfg_indicatorAccentColor = index === 0;
                    indicatorsPage.cfg_indicatorDominantColor = index === 1;
                }
                RadioButton {
                    ButtonGroup.group: indicatorColorGroup
                    text: Wrappers.i18n("Use plasma accent color")
                    checked: indicatorColor.mode === 0
                    onToggled: if (checked) indicatorColor.choose(0)
                }
                RadioButton {
                    ButtonGroup.group: indicatorColorGroup
                    text: Wrappers.i18n("Use dominant icon color")
                    checked: indicatorColor.mode === 1
                    onToggled: if (checked) indicatorColor.choose(1)
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    RadioButton {
                        id: indicatorCustomColor
                        ButtonGroup.group: indicatorColorGroup
                        text: Wrappers.i18n("Custom color")
                        checked: indicatorColor.mode === 2
                        onToggled: if (checked) indicatorColor.choose(2)
                    }
                    ConfigColorButton {
                        enabled: indicatorCustomColor.checked
                        Layout.maximumHeight: indicatorCustomColor.height
                        value: indicatorsPage.cfg_indicatorCustomColor
                        onEdited: (picked) => indicatorsPage.cfg_indicatorCustomColor = picked
                    }
                }
            }

            Label {
                text: Wrappers.i18n("Color of the active window's indicator:")
            }
            ButtonGroup { id: activeColorGroup }
            WrapRow {
                RadioButton {
                    ButtonGroup.group: activeColorGroup
                    text: Wrappers.i18nc("The active window's indicator color", "As the others")
                    checked: !indicatorsPage.cfg_indicatorActiveColorEnabled
                    onToggled: if (checked) indicatorsPage.cfg_indicatorActiveColorEnabled = false
                }
                // The color's button right by its choice.
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    RadioButton {
                        id: activeOwnColor
                        ButtonGroup.group: activeColorGroup
                        text: Wrappers.i18nc("The active window's indicator color", "Own")
                        checked: indicatorsPage.cfg_indicatorActiveColorEnabled
                        onToggled: if (checked) indicatorsPage.cfg_indicatorActiveColorEnabled = true
                    }
                    ConfigColorButton {
                        enabled: activeOwnColor.checked
                        Layout.maximumHeight: activeOwnColor.height
                        value: indicatorsPage.cfg_indicatorActiveColor
                        onEdited: (picked) => indicatorsPage.cfg_indicatorActiveColor = picked
                    }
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
                    PercentControl {
                        page: indicatorsPage
                        key: "indicatorInactiveOpacity"
                        stepSize: 5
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
