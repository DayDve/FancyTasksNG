/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform

import "../ui/code/singletones"

// Task styling: how the icon and the button look, and what happens under
// the cursor. Where the icon sits and how big it is is under Task Layout.
ConfigPage {
    id: stylePage
    fullTitle: Wrappers.i18n("Task Styling")
    description: Wrappers.i18nc("A settings section's description", "Settings for how the task buttons look.")

    readonly property bool iconsOnly: stylePage.cfg_iconOnly === 1
    // 0 = on all buttons, 1 = only on the active and hovered ones, 2 = none.
    readonly property int backgroundMode: stylePage.cfg_disableButtonSvg ? 2 : (stylePage.cfg_disableButtonInactiveSvg ? 1 : 0)

    // cfg_labelFont parsed; null for the system font.
    readonly property var labelFont: {
        try {
            const f = JSON.parse(stylePage.cfg_labelFont || "null");
            return f && f.family ? f : null;
        } catch (e) {
            return null;
        }
    }

    // The platform (KDE) dialog, as in the stock digital clock.
    Platform.FontDialog {
        id: fontDialog
        title: Wrappers.i18n("Title Font")
        modality: Qt.WindowModal
        parentWindow: stylePage.Window.window
        onAccepted: stylePage.cfg_labelFont = JSON.stringify({
            family: font.family,
            pointSize: font.pointSize,
            weight: font.weight,
            italic: font.italic,
            styleName: font.styleName
        })
    }

    ConfigTabbedPage {
        cfg_page: stylePage

        ConfigTab {
            id: iconTab
            // The look of a button: its icon's shape, and on a classic panel
            // its title.
            title: Wrappers.i18nc("Task Styling tab: the main look of a task button: its icon, title and background", "Main")
            iconName: "preferences-desktop-icons"
            framed: false
            wideMode: true

            // Why the background options below are greyed out.
            readonly property bool clipBackgroundOn: clipIconBackgroundEnabled.enabled && clipIconBackgroundEnabled.checked

            // Two panels side by side: the icon (both modes) and the title
            // text (classic panel only); one under the other when narrow.
            GridLayout {
                id: buttonPanels
                Kirigami.FormData.isSection: true
                Layout.fillWidth: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Layout.maximumWidth: Kirigami.Units.gridUnit * 40
                Layout.alignment: Qt.AlignHCenter
                columns: width >= Kirigami.Units.gridUnit * 30 ? 2 : 1
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.largeSpacing

                ConfigPanel {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    // As tall as the Text heading's row with its (i), so the
                    // two headings are level.
                    RowLayout {
                        Layout.preferredHeight: textHeadingRow.implicitHeight
                        Layout.fillHeight: false
                        Kirigami.Heading {
                            level: 4
                            type: Kirigami.Heading.Type.Primary
                            text: Wrappers.i18nc("Task button: its icon", "Icon")
                        }
                    }
                    CheckBox {
                        id: clipIconToShape
                        text: Wrappers.i18n("Clip icons to a custom shape")
                        checked: stylePage.cfg_clipIconToShape
                        onToggled: stylePage.cfg_clipIconToShape = checked
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            id: iconClipRadius
                            enabled: clipIconToShape.checked
                            spacing: Kirigami.Units.smallSpacing
                            Label {
                                text: Wrappers.i18n("Icon corner radius:")
                            }
                            Slider {
                                id: iconClipRadiusSlider
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                // No stepSize: with it the style draws a tick per step.
                                value: stylePage.cfg_iconClipRadius
                                onMoved: stylePage.cfg_iconClipRadius = Math.round(value)
                            }
                            SpinBox {
                                from: 0
                                to: 100
                                editable: true
                                value: iconClipRadiusSlider.value
                                onValueModified: stylePage.cfg_iconClipRadius = value
                                textFromValue: (value, locale) => value + "%"
                                valueFromText: (text, locale) => parseInt(text)
                            }
                        }
                    }
                    RowLayout {
                        CheckBox {
                            id: clipIconBackgroundEnabled
                            enabled: clipIconToShape.checked
                            text: Wrappers.i18n("Show background under clipped icons")
                            checked: stylePage.cfg_clipIconBackgroundEnabled
                            onToggled: stylePage.cfg_clipIconBackgroundEnabled = checked
                        }
                    }

                    RowLayout {
                        Label {
                            id: clipBackgroundColorLabel
                            enabled: iconTab.clipBackgroundOn
                            text: Wrappers.i18n("Background color source:")
                        }
                    }
                    RowLayout {
                        enabled: iconTab.clipBackgroundOn
                        spacing: Kirigami.Units.smallSpacing
                        Layout.fillWidth: true
                        ComboBox {
                            id: clipIconBackgroundColorMode
                            Layout.fillWidth: true
                            model: [
                                Wrappers.i18n("Custom color"),
                                Wrappers.i18n("Dominant icon color"),
                                Wrappers.i18n("Average icon color"),
                                Wrappers.i18n("Plasma accent color")
                            ]
                            currentIndex: stylePage.cfg_clipIconBackgroundColorMode
                            onActivated: (index) => stylePage.cfg_clipIconBackgroundColorMode = index
                        }
                        ConfigColorButton {
                            enabled: stylePage.cfg_clipIconBackgroundColorMode === 0
                            Layout.maximumHeight: clipIconBackgroundColorMode.height
                            value: stylePage.cfg_clipIconBackgroundColor
                            onEdited: (picked) => stylePage.cfg_clipIconBackgroundColor = picked
                        }
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            id: clipBackgroundOpacity
                            enabled: iconTab.clipBackgroundOn
                            spacing: Kirigami.Units.smallSpacing
                            Label {
                                text: Wrappers.i18n("Background opacity:")
                            }
                            Slider {
                                id: clipIconBackgroundOpacitySlider
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                stepSize: 5
                                value: stylePage.cfg_clipIconBackgroundOpacity
                                onMoved: stylePage.cfg_clipIconBackgroundOpacity = value
                            }
                            SpinBox {
                                from: 0
                                to: 100
                                editable: true
                                value: clipIconBackgroundOpacitySlider.value
                                onValueModified: stylePage.cfg_clipIconBackgroundOpacity = value
                                textFromValue: (value, locale) => value + "%"
                                valueFromText: (text, locale) => parseInt(text)
                            }
                        }
                    }

                    Item { implicitHeight: Kirigami.Units.smallSpacing }
                    // Dimmed: half opaque; the button under the cursor shows
                    // it as it is.
                    CheckBox {
                        text: Wrappers.i18n("Dim the icon of an inactive task")
                        checked: stylePage.cfg_iconInactive === 1
                        onToggled: stylePage.cfg_iconInactive = checked ? 1 : 0
                    }
                    CheckBox {
                        text: Wrappers.i18n("Dim the icon of a minimized task")
                        checked: stylePage.cfg_iconMinimized === 1
                        onToggled: stylePage.cfg_iconMinimized = checked ? 1 : 0
                    }
                }

                ConfigPanel {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    // A layout fills its column by default: in the stretched
                    // panel it would grow and push its heading down.
                    RowLayout {
                        id: textHeadingRow
                        Layout.fillHeight: false
                        Kirigami.Heading {
                            level: 4
                            type: Kirigami.Heading.Type.Primary
                            text: Wrappers.i18nc("Task button: its title text", "Text")
                        }
                        ConfigHint {
                            target: titleOptions
                            reason: Wrappers.i18n("Only in the classic panel mode.")
                        }
                    }
                    // Icons-only buttons have no titles.
                    ColumnLayout {
                        id: titleOptions
                        Layout.fillHeight: false
                        enabled: !stylePage.iconsOnly
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            Label {
                                id: maxTextLinesLabel
                                text: Wrappers.i18nc("Under the Text heading: how many lines a task's title takes", "Number of lines:")
                            }
                        }
                        SpinBox {
                            from: 0
                            to: 10
                            value: stylePage.cfg_maxTextLines
                            onValueModified: stylePage.cfg_maxTextLines = value
                            textFromValue: (value, locale) => value === 0 ? Wrappers.i18n("As many as fit") : Number(value).toLocaleString(locale, "f", 0)
                            valueFromText: (text, locale) => text === Wrappers.i18n("As many as fit") ? 0 : Number.fromLocaleString(locale, text)
                        }

                        RowLayout {
                            Label {
                                id: labelFontLabel
                                text: Wrappers.i18nc("Under the Text heading: the font of a task's title", "Font:")
                            }
                        }
                        RowLayout {
                            Button {
                                icon.name: "preferences-desktop-font"
                                text: stylePage.labelFont
                                    ? Wrappers.i18nc("Font size and family", "%1 pt %2", stylePage.labelFont.pointSize, stylePage.labelFont.family)
                                    : Wrappers.i18n("System font")
                                onClicked: {
                                    const f = stylePage.labelFont;
                                    // After open(): the dialog behind it is created
                                    // there, and a font set before that is lost.
                                    fontDialog.open();
                                    fontDialog.currentFont = f ? Qt.font(f) : Kirigami.Theme.defaultFont;
                                }
                            }
                            ToolButton {
                                visible: !!stylePage.labelFont
                                icon.name: "edit-reset"
                                display: AbstractButton.IconOnly
                                text: Wrappers.i18n("Use the system font")
                                ToolTip.text: text
                                ToolTip.visible: hovered
                                ToolTip.delay: Kirigami.Units.toolTipDelay
                                onClicked: stylePage.cfg_labelFont = ""
                            }
                        }
                        CheckBox {
                            text: Wrappers.i18n("Bold title of the active task")
                            checked: stylePage.cfg_titleActiveBold
                            onToggled: stylePage.cfg_titleActiveBold = checked
                        }
                        CheckBox {
                            text: Wrappers.i18n("Dim the title of a minimized task")
                            checked: stylePage.cfg_titleMinimizedDimmed
                            onToggled: stylePage.cfg_titleMinimizedDimmed = checked
                        }
                    }
                    // Takes the room the taller Icon panel leaves.
                    Item { Layout.fillHeight: true }
                }
            }
        }

        // Every icon drawn in one style (IconStylizer), so that the panel
        // looks as one set without another icon theme.
        ConfigTab {
            id: stylizationTab
            title: Wrappers.i18n("Stylization")
            iconName: "draw-brush"

            readonly property var stylizations: [0, 1, 2, 3]
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Style:")
                }
                ComboBox {
                    model: [
                        Wrappers.i18nc("No icon stylization", "None"),
                        Wrappers.i18nc("Icon stylization", "Outline"),
                        Wrappers.i18nc("Icon stylization", "Lines"),
                        Wrappers.i18nc("Icon stylization", "Monochrome")
                    ]
                    currentIndex: Math.max(0, stylizationTab.stylizations.indexOf(stylePage.cfg_iconStylization))
                    onActivated: (index) => stylePage.cfg_iconStylization = stylizationTab.stylizations[index]
                }
            }
            // With no style there's no slider: an empty row of its height
            // keeps the panel from jumping when a style is picked.
            Item {
                visible: stylePage.cfg_iconStylization === 0
                implicitHeight: Math.max(sensitivitySlider.implicitHeight, sensitivityReset.implicitHeight)
            }
            RowLayout {
                visible: stylePage.cfg_iconStylization === 1
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                Label {
                    text: Wrappers.i18n("Sensitivity:")
                }
                Slider {
                    id: sensitivitySlider
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    // No stepSize: with it the style draws a tick per step.
                    value: stylePage.cfg_iconOutlineSensitivity
                    onMoved: stylePage.cfg_iconOutlineSensitivity = Math.round(value)
                }
                Button {
                    id: sensitivityReset
                    icon.name: "edit-reset"
                    flat: true
                    enabled: stylePage.cfg_iconOutlineSensitivity !== stylePage.cfg_iconOutlineSensitivityDefault
                    onClicked: stylePage.cfg_iconOutlineSensitivity = stylePage.cfg_iconOutlineSensitivityDefault
                    ToolTip.text: Wrappers.i18n("Reset to default")
                    ToolTip.visible: hovered
                    ToolTip.delay: 1000
                }
            }
            RowLayout {
                visible: stylePage.cfg_iconStylization === 2
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                Label {
                    text: Wrappers.i18nc("Line thickness", "Thickness:")
                }
                Slider {
                    Layout.fillWidth: true
                    from: 30
                    to: 80
                    // No stepSize: with it the style draws a tick per step.
                    value: stylePage.cfg_iconLinesThickness
                    onMoved: stylePage.cfg_iconLinesThickness = Math.round(value)
                }
                Button {
                    icon.name: "edit-reset"
                    flat: true
                    enabled: stylePage.cfg_iconLinesThickness !== stylePage.cfg_iconLinesThicknessDefault
                    onClicked: stylePage.cfg_iconLinesThickness = stylePage.cfg_iconLinesThicknessDefault
                    ToolTip.text: Wrappers.i18n("Reset to default")
                    ToolTip.visible: hovered
                    ToolTip.delay: 1000
                }
            }
            RowLayout {
                visible: stylePage.cfg_iconStylization === 3
                spacing: Kirigami.Units.smallSpacing
                Item { implicitWidth: Kirigami.Units.gridUnit }
                Label {
                    text: Wrappers.i18n("Contrast:")
                }
                Slider {
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    // No stepSize: with it the style draws a tick per step.
                    value: stylePage.cfg_iconMonochromeContrast
                    onMoved: stylePage.cfg_iconMonochromeContrast = Math.round(value)
                }
                Button {
                    icon.name: "edit-reset"
                    flat: true
                    enabled: stylePage.cfg_iconMonochromeContrast !== stylePage.cfg_iconMonochromeContrastDefault
                    onClicked: stylePage.cfg_iconMonochromeContrast = stylePage.cfg_iconMonochromeContrastDefault
                    ToolTip.text: Wrappers.i18n("Reset to default")
                    ToolTip.visible: hovered
                    ToolTip.delay: 1000
                }
            }
            RowLayout {
                enabled: stylePage.cfg_iconStylization > 0
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Colorization:")
                }
                ComboBox {
                    id: iconColorization
                    model: [
                        Wrappers.i18n("Theme text color"),
                        Wrappers.i18n("Plasma accent color"),
                        Wrappers.i18n("Custom color"),
                        Wrappers.i18n("Dominant icon color"),
                        Wrappers.i18n("Average icon color")
                    ]
                    currentIndex: stylePage.cfg_iconColorization
                    onActivated: (index) => stylePage.cfg_iconColorization = index
                }
                ConfigColorButton {
                    enabled: stylePage.cfg_iconColorization === 2
                    Layout.maximumHeight: iconColorization.height
                    value: stylePage.cfg_iconColorizationColor
                    onEdited: (picked) => stylePage.cfg_iconColorizationColor = picked
                }
            }
            RowLayout {
                enabled: stylePage.cfg_iconStylization > 0
                spacing: Kirigami.Units.smallSpacing
                Label {
                    text: Wrappers.i18n("Hover highlight:")
                }
                ComboBox {
                    id: iconHoverHighlight
                    model: [
                        Wrappers.i18nc("No hover highlight", "None"),
                        Wrappers.i18n("Original icon colors"),
                        Wrappers.i18n("Plasma accent color"),
                        Wrappers.i18n("Custom color"),
                        Wrappers.i18n("Dominant icon color"),
                        Wrappers.i18n("Average icon color")
                    ]
                    currentIndex: stylePage.cfg_iconHoverHighlight
                    onActivated: (index) => stylePage.cfg_iconHoverHighlight = index
                }
                ConfigColorButton {
                    enabled: stylePage.cfg_iconHoverHighlight === 3
                    Layout.maximumHeight: iconHoverHighlight.height
                    value: stylePage.cfg_iconHoverHighlightColor
                    onEdited: (picked) => stylePage.cfg_iconHoverHighlightColor = picked
                }
            }
            // Outline and Lines color the active task's drawing with the
            // icon's average color: nothing to do when every icon already
            // has its own color.
            readonly property bool ownColors: (stylePage.cfg_iconStylization === 1 || stylePage.cfg_iconStylization === 2)
                && stylePage.cfg_iconColorization >= 3
            RowLayout {
                CheckBox {
                    id: activeInColor
                    enabled: stylePage.cfg_iconStylization > 0 && !stylizationTab.ownColors
                    text: Wrappers.i18n("Active task in color")
                    checked: stylePage.cfg_iconActiveInColor
                    onToggled: stylePage.cfg_iconActiveInColor = checked
                }
                ConfigHint {
                    target: activeInColor
                    reason: stylizationTab.ownColors ? Wrappers.i18n("Icons are already in their own colors.") : ""
                }
            }
        }

        // A custom icon per app, on this widget only.
        ConfigTab {
            title: Wrappers.i18n("Icon Replacements")
            iconName: "document-replace"
            framed: false
            // Otherwise the form takes itself for narrow, squeezes its grid
            // to 32 grid units in the middle and the panels stick out on
            // the right.
            wideMode: true

            IconReplacementList {
                page: stylePage
                Layout.fillWidth: true
                // Across the whole form, not in its field column.
                Kirigami.FormData.isSection: true
            }
        }

        ConfigTab {
            title: Wrappers.i18n("Background")
            iconName: "fill-color"

            Label {
                text: Wrappers.i18n("Button background:")
            }
            ComboBox {
                Layout.fillWidth: true
                Layout.minimumWidth: Kirigami.Units.gridUnit * 14
                model: [
                    Wrappers.i18n("On all buttons"),
                    Wrappers.i18n("Only on the active and hovered buttons"),
                    Wrappers.i18n("None")
                ]
                currentIndex: stylePage.backgroundMode
                onActivated: (index) => {
                    stylePage.cfg_disableButtonSvg = index === 2;
                    stylePage.cfg_disableButtonInactiveSvg = index === 1;
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                Label {
                    id: buttonColorsLabel
                    enabled: stylePage.backgroundMode !== 2
                    text: Wrappers.i18n("Button Colors:")
                }
                ConfigHint {
                    target: buttonColorsLabel
                    reason: Wrappers.i18n("Buttons have no background.")
                }
            }
            RowLayout {
                enabled: stylePage.backgroundMode !== 2
                spacing: Kirigami.Units.smallSpacing
                Layout.fillWidth: true

                ComboBox {
                    id: buttonColorCombo
                    Layout.fillWidth: true
                    model: [
                        Wrappers.i18n("Using Plasma Style/Accent"),
                        Wrappers.i18n("Use dominant icon color"),
                        Wrappers.i18n("Custom color")
                    ]
                    currentIndex: {
                        if (!stylePage.cfg_buttonColorize)
                            return 0;
                        return stylePage.cfg_buttonColorizeDominant ? 1 : 2;
                    }
                    onActivated: (index) => {
                        stylePage.cfg_buttonColorize = index !== 0;
                        stylePage.cfg_buttonColorizeDominant = index === 1;
                    }
                }
                ConfigColorButton {
                    enabled: stylePage.cfg_buttonColorize && !stylePage.cfg_buttonColorizeDominant
                    Layout.maximumHeight: buttonColorCombo.height
                    value: stylePage.cfg_buttonColorizeCustom
                    onEdited: (picked) => stylePage.cfg_buttonColorizeCustom = picked
                }
            }
            RowLayout {
                CheckBox {
                    id: buttonColorizeInactive
                    enabled: stylePage.backgroundMode === 0 && stylePage.cfg_buttonColorize
                    text: Wrappers.i18n("Colorize inactive buttons")
                    checked: stylePage.cfg_buttonColorizeInactive
                    onToggled: stylePage.cfg_buttonColorizeInactive = checked
                }
                ConfigHint {
                    target: buttonColorizeInactive
                    reason: stylePage.backgroundMode !== 0 ? Wrappers.i18n("Only when all buttons have a background.")
                        : Wrappers.i18n("Choose a button color other than the Plasma style first.")
                }
            }
        }

        ConfigTab {
            id: hoverTab
            title: Wrappers.i18nc("Tab with the hover zoom and the cursor glow", "Effects")
            iconName: "followmouse"

            // A classic panel ignores it (see Task.qml). One list for two
            // settings: zoom off, or on with its style.
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: hoverEffect
                    enabled: stylePage.iconsOnly
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("On hover:")
                    }
                    ComboBox {
                        Layout.fillWidth: true
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
                        model: [Wrappers.i18nc("Hover effect", "No effect"), Wrappers.i18nc("Hover effect", "Simple zoom"), Wrappers.i18nc("Hover effect", "Parabola")]
                        currentIndex: stylePage.cfg_taskHoverEffect ? 1 + stylePage.cfg_taskHoverEffectStyle : 0
                        onActivated: (index) => {
                            stylePage.cfg_taskHoverEffect = index > 0;
                            if (index > 0)
                                stylePage.cfg_taskHoverEffectStyle = index - 1;
                        }
                    }
                }
                ConfigHint {
                    target: hoverEffect
                    reason: Wrappers.i18n("Only in the icons-only mode.")
                }
            }

            readonly property bool zoomOn: stylePage.iconsOnly && stylePage.cfg_taskHoverEffect
            readonly property string zoomReason: stylePage.iconsOnly ? ""
                : Wrappers.i18n("Only in the icons-only mode.")

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: iconZoomFactor
                    enabled: hoverTab.zoomOn
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18nc("Icon zoom on hover, followed by a number of pixels", "Zoom by:")
                    }
                    SpinBox {
                        from: 0
                        to: 50
                        stepSize: 1
                        value: stylePage.cfg_iconZoomFactor
                        onValueModified: stylePage.cfg_iconZoomFactor = value
                    }
                    Label {
                        text: Wrappers.i18nc("Pixels, after a number", "px")
                    }
                }
                ConfigHint {
                    target: iconZoomFactor
                    reason: hoverTab.zoomReason
                }
            }
            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                RowLayout {
                    id: iconZoomDuration
                    enabled: hoverTab.zoomOn
                    spacing: Kirigami.Units.smallSpacing
                    Label {
                        text: Wrappers.i18n("Zoom animation duration (ms):")
                    }
                    SpinBox {
                        from: 0
                        to: 1000
                        stepSize: 50
                        value: stylePage.cfg_iconZoomDuration
                        onValueModified: stylePage.cfg_iconZoomDuration = value
                    }
                }
                ConfigHint {
                    target: iconZoomDuration
                    reason: hoverTab.zoomReason
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                CheckBox {
                    id: cursorGlow
                    enabled: stylePage.iconsOnly
                    text: Wrappers.i18n("Glow following the cursor over task buttons")
                    checked: stylePage.cfg_cursorGlow
                    onToggled: stylePage.cfg_cursorGlow = checked
                }
                ConfigHint {
                    target: cursorGlow
                    reason: Wrappers.i18n("Only in the icons-only mode.")
                }
            }
        }
    }
}
