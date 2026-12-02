/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform

import "../ui/code/singletones"
import "../ui/code/tools.js" as TaskTools

// Task styling: how the icon and the button look, and what happens under
// the cursor. Where the icon sits and how big it is is under Task Layout.
ConfigPage {
    id: stylePage
    fullTitle: Wrappers.i18n("Task Styling")
    description: Wrappers.i18nc("A settings section's description", "Settings for how the task buttons look.")

    readonly property bool iconsOnly: stylePage.cfg_iconOnly === 1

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
                // Side by side only when both fit at their own width.
                columns: children.length > 1 && width >= children[0].implicitWidth + children[1].implicitWidth + columnSpacing ? 2 : 1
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
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18n("Clip icons to a custom shape")
                        checked: stylePage.cfg_clipIconToShape
                        onToggled: stylePage.cfg_clipIconToShape = checked
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            id: iconClipRadius
                            Layout.fillWidth: true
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
                            ResetButton {
                                page: stylePage
                                key: "iconClipRadius"
                                suffix: "%"
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: clipIconBackgroundEnabled
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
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
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            id: clipBackgroundOpacity
                            Layout.fillWidth: true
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
                            ResetButton {
                                page: stylePage
                                key: "clipIconBackgroundOpacity"
                                suffix: "%"
                            }
                        }
                    }

                    Item { implicitHeight: Kirigami.Units.smallSpacing }
                    // Dimmed: half opaque; the button under the cursor shows
                    // it as it is.
                    CheckBox {
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18n("Dim the icon of an inactive task")
                        checked: stylePage.cfg_iconInactive === 1
                        onToggled: stylePage.cfg_iconInactive = checked ? 1 : 0
                    }
                    CheckBox {
                        Layout.fillWidth: true
                        Layout.maximumWidth: Math.ceil(implicitWidth)
                        text: Wrappers.i18n("Dim the icon of a minimized task")
                        checked: stylePage.cfg_iconMinimized === 1
                        onToggled: stylePage.cfg_iconMinimized = checked ? 1 : 0
                    }
                    // Moved here from App Signals › Attention request.
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: animateAttentionStatus
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            enabled: stylePage.iconsOnly
                            text: Wrappers.i18n("Animate task icon when a window wants attention")
                            checked: stylePage.cfg_animateAttentionStatus
                            onToggled: stylePage.cfg_animateAttentionStatus = checked
                        }
                        ConfigHint {
                            target: animateAttentionStatus
                            reason: Wrappers.i18n("Only in the icons-only mode.")
                        }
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
                        RowLayout {
                            SpinBox {
                                from: 0
                                to: 10
                                value: stylePage.cfg_maxTextLines
                                onValueModified: stylePage.cfg_maxTextLines = value
                                textFromValue: (value, locale) => value === 0 ? Wrappers.i18n("As many as fit") : Number(value).toLocaleString(locale, "f", 0)
                                valueFromText: (text, locale) => text === Wrappers.i18n("As many as fit") ? 0 : Number.fromLocaleString(locale, text)
                            }
                            ResetButton {
                                page: stylePage
                                key: "maxTextLines"
                                textFromValue: (value) => value === 0 ? Wrappers.i18n("As many as fit") : Number(value).toLocaleString(Qt.locale(), "f", 0)
                            }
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
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Bold title of the active task")
                            checked: stylePage.cfg_titleActiveBold
                            onToggled: stylePage.cfg_titleActiveBold = checked
                        }
                        CheckBox {
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Dim the title of a minimized task")
                            checked: stylePage.cfg_titleMinimizedDimmed
                            onToggled: stylePage.cfg_titleMinimizedDimmed = checked
                        }
                    }
                    // Takes the room the taller Icon panel leaves.
                    Item { Layout.fillHeight: true }
                }

                // The background of a button in each state of its task, under the
                // other two: a scheme sets them all; a change that matches no
                // scheme makes it "Custom". The samples show each state.
                ConfigPanel {
                    id: backgroundPanel
                    Layout.columnSpan: buttonPanels.columns
                    Layout.preferredWidth: 1

                    function currentValues(): var {
                        const values = {};
                        for (const key of TaskTools.taskStateKeys)
                            values[key] = stylePage["cfg_" + key];
                        return values;
                    }
                    // The scheme the states make, "Custom" when none.
                    readonly property int scheme: TaskTools.matchTaskStatesPreset(backgroundPanel.currentValues())
                    function setMode(key: string, mode: int): void {
                        stylePage["cfg_" + key] = mode;
                    }
                    function applyPreset(index: int): void {
                        const preset = TaskTools.taskStatesPreset(index);
                        if (preset) {
                            for (const key of TaskTools.taskStateKeys)
                                stylePage["cfg_" + key] = preset[key];
                        }
                    }

                    RowLayout {
                        Kirigami.Heading {
                            level: 4
                            type: Kirigami.Heading.Type.Primary
                            text: Wrappers.i18nc("Task button: its background", "Background")
                        }
                        ConfigHint {
                            info: Wrappers.i18n("The brightness of the background in each state comes from the Plasma theme.")
                        }
                    }
                    WrapRow {
                        // Level with the middle of the sample panel, not of
                        // the panel and the names under it.
                        RowLayout {
                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: Math.max(0, Math.round((backgroundSamples.panelHeight - implicitHeight) / 2))
                            Label {
                                text: Wrappers.i18nc("A ready-made set of the button backgrounds", "Scheme:")
                            }
                            ComboBox {
                                model: [
                                    Wrappers.i18nc("Background scheme", "Standard"),
                                    Wrappers.i18nc("Background scheme: each button's background in its own icon's color", "Adaptive"),
                                    Wrappers.i18nc("Background scheme: a background only where it tells something (the active window, the hovered button, attention)", "Accent"),
                                    Wrappers.i18nc("Background scheme: a background only on the hovered button and on attention", "Minimal"),
                                    Wrappers.i18nc("Background scheme", "Custom")
                                ]
                                currentIndex: backgroundPanel.scheme
                                onActivated: (index) => backgroundPanel.applyPreset(index)
                            }
                            ConfigHint {
                                info: Wrappers.i18n("A scheme is a ready-made set of background settings of a task button for its states.\nStandard ‒ as in Plasma's task manager.\nAdaptive ‒ the button's background based on the main color of the icon.\nAccent ‒ only active, hovered and demanding attention.\nMinimal ‒ only hovered and demanding attention.")
                            }
                        }
                        BackgroundSamples {
                            id: backgroundSamples
                            cfgPage: stylePage
                        }
                    }

                    Item { implicitHeight: Kirigami.Units.smallSpacing }

                    Label {
                        text: Wrappers.i18n("Background color of the task button:")
                    }
                    // A row per state: what its button's background is. The
                    // own color only with "Own color".
                    Repeater {
                        model: [
                            { key: "backgroundActive", text: Wrappers.i18nc("Task state", "Active") },
                            { key: "backgroundInactive", text: Wrappers.i18nc("Task state", "Inactive") },
                            { key: "backgroundMinimized", text: Wrappers.i18nc("Task state", "Minimized") },
                            { key: "backgroundHovered", text: Wrappers.i18nc("Task state", "Hovered") },
                            { key: "backgroundAttention", text: Wrappers.i18nc("Task state", "Demands attention"), noIconColor: true }
                        ]
                        RowLayout {
                            id: stateRow
                            required property var modelData
                            // The values of the choices, without "In the icon's
                            // color" for attention (it has its own color).
                            readonly property var modes: stateRow.modelData.noIconColor ? [0, 1, 3] : [0, 1, 2, 3]
                            readonly property int mode: stylePage["cfg_" + stateRow.modelData.key]
                            Layout.fillWidth: true
                            spacing: Kirigami.Units.largeSpacing
                            // In a narrow window the name wraps and the list
                            // narrows, instead of sticking out of the panel.
                            Label {
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 9
                                Layout.minimumWidth: Kirigami.Units.gridUnit * 4
                                Layout.fillWidth: true
                                Layout.maximumWidth: Kirigami.Units.gridUnit * 9
                                text: stateRow.modelData.text
                                wrapMode: Text.Wrap
                            }
                            ComboBox {
                                Layout.minimumWidth: Kirigami.Units.gridUnit * 6
                                Layout.preferredWidth: Math.max(implicitWidth, Kirigami.Units.gridUnit * 10)
                                Layout.fillWidth: true
                                Layout.maximumWidth: Layout.preferredWidth
                                model: stateRow.modes.map(m => [
                                    Wrappers.i18nc("A button's background", "None"),
                                    Wrappers.i18nc("A button's background", "Standard"),
                                    Wrappers.i18nc("A button's background", "In the icon's color"),
                                    Wrappers.i18nc("A button's background", "Own color")
                                ][m])
                                currentIndex: Math.max(0, stateRow.modes.indexOf(stateRow.mode))
                                onActivated: (index) => backgroundPanel.setMode(stateRow.modelData.key, stateRow.modes[index])
                            }
                            ConfigColorButton {
                                visible: stateRow.mode === 3
                                value: stylePage["cfg_" + stateRow.modelData.key + "Color"]
                                onEdited: (picked) => stylePage["cfg_" + stateRow.modelData.key + "Color"] = picked
                            }
                        }
                    }

                }

                // The border of a button, apart from its background: it stays
                // around a see-through one.
                ConfigPanel {
                    Layout.columnSpan: buttonPanels.columns
                    Layout.preferredWidth: 1
                    Kirigami.Heading {
                        level: 4
                        type: Kirigami.Heading.Type.Primary
                        text: Wrappers.i18nc("Task button: its border", "Border")
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: useBorders
                            Layout.fillWidth: true
                            Layout.maximumWidth: Math.ceil(implicitWidth)
                            text: Wrappers.i18n("Show the button border from the Plasma theme")
                            checked: stylePage.cfg_useBorders
                            onToggled: stylePage.cfg_useBorders = checked
                        }
                        ConfigHint {
                            target: useBorders
                            info: Wrappers.i18n("How the border looks is up to the Plasma theme.")
                        }
                    }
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
                Layout.fillWidth: true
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
                ResetButton {
                    id: sensitivityReset
                    page: stylePage
                    key: "iconOutlineSensitivity"
                    valueShown: false
                }
            }
            RowLayout {
                Layout.fillWidth: true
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
                ResetButton {
                    page: stylePage
                    key: "iconLinesThickness"
                    valueShown: false
                }
            }
            RowLayout {
                Layout.fillWidth: true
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
                ResetButton {
                    page: stylePage
                    key: "iconMonochromeContrast"
                    valueShown: false
                }
            }
            WrapRow {
                enabled: stylePage.cfg_iconStylization > 0
                Label {
                    text: Wrappers.i18n("Colorization:")
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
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
            }
            WrapRow {
                enabled: stylePage.cfg_iconStylization > 0
                Label {
                    text: Wrappers.i18n("Hover highlight:")
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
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
            }
            // Outline and Lines color the active task's drawing with the
            // icon's average color: nothing to do when every icon already
            // has its own color.
            readonly property bool ownColors: (stylePage.cfg_iconStylization === 1 || stylePage.cfg_iconStylization === 2)
                && stylePage.cfg_iconColorization >= 3
            // Greyed out with no (i): what turns it off, Colorization, is
            // right above it.
            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: activeInColor
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                    enabled: stylePage.cfg_iconStylization > 0 && !stylizationTab.ownColors
                    text: Wrappers.i18n("Active task in color")
                    checked: stylePage.cfg_iconActiveInColor
                    onToggled: stylePage.cfg_iconActiveInColor = checked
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
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 6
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
                    ResetButton {
                        page: stylePage
                        key: "iconZoomFactor"
                        suffix: " px"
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
                    ResetButton {
                        page: stylePage
                        key: "iconZoomDuration"
                    }
                }
                ConfigHint {
                    target: iconZoomDuration
                    reason: hoverTab.zoomReason
                }
            }

            Item { height: Kirigami.Units.largeSpacing }

            RowLayout {
                Layout.fillWidth: true
                CheckBox {
                    id: cursorGlow
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.ceil(implicitWidth)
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
