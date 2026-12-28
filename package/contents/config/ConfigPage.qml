/*
    SPDX-FileCopyrightText: 2024-2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

import "../ui/code/singletones"

Kirigami.Page {
    id: configPage

    // --- Properties to silence KCM errors ---
    // Defaults for existing aliases
    // --- General ---

    // Not from main.xml - the containment layout manager writes these into
    // the same KConfig group when the widget is resized in the panel (see
    // panelspacer's main.xml for the matching type/name), so they show up in
    // Plasmoid.configuration.keys() and get pushed as initial properties
    // just like any other setting. Kept manually since sync_defaults.py only
    // knows about this plasmoid's own main.xml.
    // Both can be undefined, which only fits a var: from Qt 6.12 on, a page
    // whose initial property can't be set isn't created at all.
    property var cfg_expanding
    property var cfg_expandingDefault
    property var cfg_length
    property var cfg_lengthDefault

    property bool cfg_showOnlyCurrentScreen: false
    property bool cfg_showOnlyCurrentScreenDefault: false
    property bool cfg_showOnlyCurrentDesktop: false
    property bool cfg_showOnlyCurrentDesktopDefault: true
    property bool cfg_showOnlyCurrentActivity: false
    property bool cfg_showOnlyCurrentActivityDefault: true
    property bool cfg_reverseFilters: false
    property bool cfg_reverseFiltersDefault: false
    property int cfg_minimizedFilter: 0
    property int cfg_minimizedFilterDefault: 0
    property bool cfg_unhideOnAttention: false
    property bool cfg_unhideOnAttentionDefault: true
    property bool cfg_animateAttentionStatus: true
    property bool cfg_animateAttentionStatusDefault: true
    property bool cfg_attentionCustomColorEnabled: false
    property bool cfg_attentionCustomColorEnabledDefault: false
    property string cfg_attentionCustomColor: ""
    property string cfg_attentionCustomColorDefault: "#ff9800"
    property bool cfg_menuMoveToDesktop: true
    property bool cfg_menuMoveToDesktopDefault: true
    property bool cfg_hideMoveToDesktopMenuWithOneDesktop: true
    property bool cfg_hideMoveToDesktopMenuWithOneDesktopDefault: true
    property int cfg_maxStripes: 0
    property int cfg_maxStripesDefault: 1
    property int cfg_maxButtonLength: 0
    property int cfg_maxButtonLengthDefault: 200
    property bool cfg_fitButtonToText: false
    property bool cfg_fitButtonToTextDefault: false
    property int cfg_minFitButtonLength: 0
    property int cfg_minFitButtonLengthDefault: 80
    property bool cfg_forceStripes: false
    property bool cfg_forceStripesDefault: false
    property bool cfg_enableToolTips: true
    property bool cfg_enableToolTipsDefault: true
    property bool cfg_hideLauncherToolTips: false
    property bool cfg_hideLauncherToolTipsDefault: false
    property bool cfg_showToolTips: true
    property bool cfg_showToolTipsDefault: true
    property bool cfg_tooltipMatchWindowAspectRatio: false
    property bool cfg_tooltipMatchWindowAspectRatioDefault: false
    property int cfg_tooltipThumbnailScale: 100
    property int cfg_tooltipThumbnailScaleDefault: 100
    property int cfg_wheelAction: 1
    property int cfg_wheelActionDefault: 2
    property int cfg_wheelCtrlAction: 2
    property int cfg_wheelCtrlActionDefault: 5
    property bool cfg_wheelCtrlActionEnabled: true
    property bool cfg_wheelCtrlActionEnabledDefault: true
    property int cfg_wheelGroupAction: -1
    property int cfg_wheelGroupActionDefault: -1
    property int cfg_wheelCtrlGroupAction: -1
    property int cfg_wheelCtrlGroupActionDefault: -1
    property bool cfg_wheelShiftSystemVolumeEnabled: true
    property bool cfg_wheelShiftSystemVolumeEnabledDefault: true
    property int cfg_wheelEmptyAction: -1
    property int cfg_wheelEmptyActionDefault: -1
    property int cfg_wheelCtrlEmptyAction: -1
    property int cfg_wheelCtrlEmptyActionDefault: -1
    property bool cfg_showMediaControls: true
    property bool cfg_showMediaControlsDefault: true
    property int cfg_tooltipVolumeControls: -1
    property int cfg_tooltipVolumeControlsDefault: -1
    property bool cfg_highlightWindows: true
    property bool cfg_highlightWindowsDefault: true
    property bool cfg_indicateAudioStreams: true
    property bool cfg_indicateAudioStreamsDefault: true
    property bool cfg_showAppSignals: true
    property bool cfg_showAppSignalsDefault: true
    property int cfg_iconScale: 100
    property int cfg_iconScaleDefault: 100
    property int cfg_iconSizePx: 32
    property int cfg_iconSizePxDefault: 32
    property bool cfg_iconSizeOverride: false
    property bool cfg_iconSizeOverrideDefault: false

    // --- Preview Config ---
    property bool cfg_fill: false
    property bool cfg_fillDefault: true
    property int cfg_fillAlignment: 0
    property int cfg_fillAlignmentDefault: 0
    property bool cfg_taskHoverEffect: true
    property bool cfg_taskHoverEffectDefault: true
    property int cfg_taskHoverEffectStyle: 0
    property int cfg_taskHoverEffectStyleDefault: 0
    property int cfg_maxTextLines: 1
    property int cfg_maxTextLinesDefault: 0
    property string cfg_labelFont: ""
    property string cfg_labelFontDefault: ""
    property bool cfg_taskEntryShortcuts: true
    property bool cfg_taskEntryShortcutsDefault: true
    property bool cfg_showTaskNumbers: true
    property bool cfg_showTaskNumbersDefault: true
    property bool cfg_keyboardHints: false
    property bool cfg_keyboardHintsDefault: false
    property bool cfg_letterJumpTimeoutEnabled: true
    property bool cfg_letterJumpTimeoutEnabledDefault: true
    property int cfg_letterJumpTimeout: 5
    property int cfg_letterJumpTimeoutDefault: 5
    property bool cfg_minimizeActiveTaskOnClick: true
    property bool cfg_minimizeActiveTaskOnClickDefault: true
    property bool cfg_reverseMode: false
    property bool cfg_reverseModeDefault: false
    property int cfg_iconSpacing: 4
    property int cfg_iconSpacingDefault: 1
    property bool cfg_useBorders: true
    property bool cfg_useBordersDefault: true
    property int cfg_taskSpacingSize: 0
    property int cfg_taskSpacingSizeDefault: 0
    property bool cfg_overridePlasmaButtonDirection: false
    property bool cfg_overridePlasmaButtonDirectionDefault: false
    property int cfg_plasmaButtonDirection: 0
    property int cfg_plasmaButtonDirectionDefault: 0
    property int cfg_iconZoomFactor: 0
    property int cfg_iconZoomFactorDefault: 20
    property int cfg_iconZoomDuration: 200
    property int cfg_iconZoomDurationDefault: 250

    // --- Appearance / Behavior ---
    property int cfg_groupingStrategy: 0
    property int cfg_groupingStrategyDefault: 1
    property int cfg_iconOnly: 0
    property int cfg_iconOnlyDefault: 1
    property int cfg_groupedTaskVisualization: 0
    property int cfg_groupedTaskVisualizationDefault: 0
    property int cfg_sortingStrategy: 0
    property int cfg_sortingStrategyDefault: 0

    property int cfg_mediaControlsLocation: 0
    property int cfg_mediaControlsLocationDefault: 0
    property int cfg_groupMediaControls: 0
    property int cfg_groupMediaControlsDefault: 0
    property bool cfg_systemMonitorMenuItem: false
    property bool cfg_systemMonitorMenuItemDefault: false

    property bool cfg_groupPopups: true
    property bool cfg_groupPopupsDefault: true
    property bool cfg_groupWindowCount: true
    property bool cfg_groupWindowCountDefault: true

    property var cfg_groupingAppIdBlacklist: []
    property var cfg_groupingAppIdBlacklistDefault: []
    property var cfg_groupingLauncherUrlBlacklist: []
    property var cfg_groupingLauncherUrlBlacklistDefault: []
    property var cfg_launchers: []
    property var cfg_launchersDefault: ["applications:systemsettings.desktop", "applications:org.kde.discover.desktop", "preferred://filemanager", "preferred://browser"]
    property int cfg_middleClickAction: 0
    property int cfg_middleClickActionDefault: 2

    // --- Task Button Appearance ---
    property bool cfg_buttonColorize: false
    property bool cfg_buttonColorizeDefault: false
    property bool cfg_buttonColorizeInactive: false
    property bool cfg_buttonColorizeInactiveDefault: false
    property bool cfg_buttonColorizeDominant: false
    property bool cfg_buttonColorizeDominantDefault: true
    property string cfg_buttonColorizeCustom: ""
    property string cfg_buttonColorizeCustomDefault: "#FFFFFF"
    property bool cfg_disableButtonSvg: false
    property bool cfg_disableButtonSvgDefault: false
    property bool cfg_disableButtonInactiveSvg: false
    property bool cfg_disableButtonInactiveSvgDefault: false
    property bool cfg_backgroundsMigrated: false
    property bool cfg_backgroundsMigratedDefault: false
    property int cfg_backgroundActive: 1
    property int cfg_backgroundActiveDefault: 1
    property string cfg_backgroundActiveColor: "#9b59b6"
    property string cfg_backgroundActiveColorDefault: "#9b59b6"
    property int cfg_backgroundInactive: 1
    property int cfg_backgroundInactiveDefault: 1
    property string cfg_backgroundInactiveColor: "#9b59b6"
    property string cfg_backgroundInactiveColorDefault: "#9b59b6"
    property int cfg_backgroundMinimized: 1
    property int cfg_backgroundMinimizedDefault: 1
    property string cfg_backgroundMinimizedColor: "#9b59b6"
    property string cfg_backgroundMinimizedColorDefault: "#9b59b6"
    property int cfg_backgroundHovered: 1
    property int cfg_backgroundHoveredDefault: 1
    property string cfg_backgroundHoveredColor: "#9b59b6"
    property string cfg_backgroundHoveredColorDefault: "#9b59b6"
    property int cfg_backgroundAttention: 1
    property int cfg_backgroundAttentionDefault: 1
    property string cfg_backgroundAttentionColor: "#ff9800"
    property string cfg_backgroundAttentionColorDefault: "#ff9800"
    property bool cfg_iconHoverBrighten: false
    property bool cfg_iconHoverBrightenDefault: false
    property bool cfg_iconInactive: false
    property bool cfg_iconInactiveDefault: false
    property bool cfg_iconMinimized: true
    property bool cfg_iconMinimizedDefault: true
    property bool cfg_titleActiveBold: true
    property bool cfg_titleActiveBoldDefault: true
    property bool cfg_titleMinimizedDimmed: true
    property bool cfg_titleMinimizedDimmedDefault: true

    property bool cfg_clipIconToShape: false
    property bool cfg_clipIconToShapeDefault: false
    property int cfg_iconClipRadius: 50
    property int cfg_iconClipRadiusDefault: 50
    property bool cfg_clipIconBackgroundEnabled: false
    property bool cfg_clipIconBackgroundEnabledDefault: false
    property string cfg_clipIconBackgroundColor: "#000000"
    property string cfg_clipIconBackgroundColorDefault: "#000000"
    property int cfg_clipIconBackgroundOpacity: 20
    property int cfg_clipIconBackgroundOpacityDefault: 20
    property int cfg_clipIconBackgroundColorMode: 0
    property int cfg_clipIconBackgroundColorModeDefault: 0

    // --- Indicators ---
    property int cfg_indicatorsEnabled: 1
    property int cfg_indicatorsEnabledDefault: 0
    property int cfg_indicatorProgressStyle: 0
    property int cfg_indicatorProgressStyleDefault: 1
    property string cfg_indicatorProgressColor: ""
    property string cfg_indicatorProgressColorDefault: "#00FF00"
    property int cfg_indicatorProgressThickness: 2
    property int cfg_indicatorProgressThicknessDefault: 2
    property int cfg_indicatorProgressOpacity: 100
    property int cfg_indicatorProgressOpacityDefault: 100
    property bool cfg_indicatorsAnimated: true
    property bool cfg_indicatorsAnimatedDefault: true
    property int cfg_groupIconEnabled: 0
    property int cfg_groupIconEnabledDefault: 1
    property int cfg_indicatorLocation: 0
    property int cfg_indicatorLocationDefault: 0
    property int cfg_indicatorStyle: 0
    property int cfg_indicatorStyleDefault: 0
    property bool cfg_indicatorActiveFill: false
    property bool cfg_indicatorActiveFillDefault: true
    property bool cfg_indicatorActiveColorEnabled: false
    property bool cfg_indicatorActiveColorEnabledDefault: false
    property string cfg_indicatorActiveColor: ""
    property string cfg_indicatorActiveColorDefault: "#f67400"
    property bool cfg_indicatorsMigrated: false
    property bool cfg_indicatorsMigratedDefault: false
    property int cfg_indicatorMaxLimit: 0
    property int cfg_indicatorMaxLimitDefault: 4
    property bool cfg_indicatorDesaturate: false
    property bool cfg_indicatorDesaturateDefault: false

    property int cfg_indicatorEdgeOffset: 0
    property int cfg_indicatorEdgeOffsetDefault: 0
    property int cfg_indicatorSize: 0
    property int cfg_indicatorSizeDefault: 4
    property int cfg_indicatorLength: 0
    property int cfg_indicatorLengthDefault: 8
    property int cfg_indicatorRadius: 0
    property int cfg_indicatorRadiusDefault: 0
    property int cfg_indicatorShrink: 0
    property int cfg_indicatorShrinkDefault: 4

    property int cfg_indicatorActiveLength: 12
    property int cfg_indicatorActiveLengthDefault: 12
    property int cfg_indicatorActiveSize: 5
    property int cfg_indicatorActiveSizeDefault: 5
    property int cfg_indicatorHoverLength: 14
    property int cfg_indicatorHoverLengthDefault: 14
    property int cfg_indicatorHoverSize: 5
    property int cfg_indicatorHoverSizeDefault: 5
    property bool cfg_indicatorResize: true
    property bool cfg_indicatorResizeDefault: true
    property bool cfg_indicatorHoverSeparate: false
    property bool cfg_indicatorHoverSeparateDefault: false
    property bool cfg_indicatorGroupSeparate: false
    property bool cfg_indicatorGroupSeparateDefault: false
    property int cfg_indicatorGroupLength: 10
    property int cfg_indicatorGroupLengthDefault: 10
    property int cfg_indicatorGroupSize: 3
    property int cfg_indicatorGroupSizeDefault: 3
    property bool cfg_indicatorShowPlus: true
    property bool cfg_indicatorShowPlusDefault: true
    property bool cfg_indicatorHighlightActive: true
    property bool cfg_indicatorHighlightActiveDefault: true
    property bool cfg_indicatorDimInactive: false
    property bool cfg_indicatorDimInactiveDefault: false
    property int cfg_indicatorInactiveOpacity: 40
    property int cfg_indicatorInactiveOpacityDefault: 40
    property int cfg_indicatorAlignment: 0
    property int cfg_indicatorAlignmentDefault: 0
    property bool cfg_indicatorDominantColor: false
    property bool cfg_indicatorDominantColorDefault: false
    property bool cfg_indicatorAccentColor: false
    property bool cfg_indicatorAccentColorDefault: true
    property string cfg_indicatorCustomColor: ""
    property string cfg_indicatorCustomColorDefault: "#ffffff"
    property bool cfg_indicatorOverride: false
    property bool cfg_indicatorOverrideDefault: false
    property bool cfg_iconScaleFromEdge: false
    property bool cfg_iconScaleFromEdgeDefault: true
    property int cfg_iconEdgeOffset: 0
    property int cfg_iconEdgeOffsetDefault: 0
    property bool cfg_showBadges: true
    property bool cfg_showBadgesDefault: true
    property bool cfg_badgeHighlightNew: true
    property bool cfg_badgeHighlightNewDefault: true
    property bool cfg_smokeExplosionOnClose: false
    property bool cfg_smokeExplosionOnCloseDefault: false
    property int cfg_closeAnimation: 0
    property int cfg_closeAnimationDefault: 0
    property bool cfg_cursorGlow: false
    property bool cfg_cursorGlowDefault: false
    property int cfg_iconStylization: 0
    property int cfg_iconStylizationDefault: 0
    property int cfg_iconOutlineSensitivity: 50
    property int cfg_iconOutlineSensitivityDefault: 50
    property int cfg_iconLinesThickness: 50
    property int cfg_iconLinesThicknessDefault: 50
    property int cfg_iconMonochromeContrast: 120
    property int cfg_iconMonochromeContrastDefault: 120
    property int cfg_iconColorization: 0
    property int cfg_iconColorizationDefault: 0
    property string cfg_iconColorizationColor: "#ffffff"
    property string cfg_iconColorizationColorDefault: "#ffffff"
    property int cfg_iconHoverHighlight: 1
    property int cfg_iconHoverHighlightDefault: 1
    property string cfg_iconHoverHighlightColor: "#ffffff"
    property string cfg_iconHoverHighlightColorDefault: "#ffffff"
    property bool cfg_iconActiveInColor: false
    property bool cfg_iconActiveInColorDefault: false
    property string cfg_iconReplacements: ""
    property string cfg_iconReplacementsDefault: ""
    property bool cfg_clickFeedback: false
    property bool cfg_clickFeedbackDefault: false
    property bool cfg_unpinByDrag: false
    property bool cfg_unpinByDragDefault: false
    property bool cfg_unpinByDragExplosion: false
    property bool cfg_unpinByDragExplosionDefault: false
    property int cfg_unpinAnimation: 0
    property int cfg_unpinAnimationDefault: 0
    property bool cfg_showBadgesOnLaunchers: true
    property bool cfg_showBadgesOnLaunchersDefault: true
    property int cfg_badgeDotMode: 2
    property int cfg_badgeDotModeDefault: 2
    property int cfg_badgeDotThreshold: 10
    property int cfg_badgeDotThresholdDefault: 10
    property bool cfg_badgeAutoPosition: true
    property bool cfg_badgeAutoPositionDefault: true
    property int cfg_badgeCountCorner: 1
    property int cfg_badgeCountCornerDefault: 1
    property int cfg_badgeAudioCorner: 0
    property int cfg_badgeAudioCornerDefault: 0
    property int cfg_badgeColorMode: 0
    property int cfg_badgeColorModeDefault: 0
    property string cfg_badgeCustomColor: "#ff3b30"
    property string cfg_badgeCustomColorDefault: "#ff3b30"
    property bool cfg_menuAppActions: true
    property bool cfg_menuAppActionsDefault: true
    property bool cfg_menuPlaces: true
    property bool cfg_menuPlacesDefault: true
    property bool cfg_menuRecentFiles: true
    property bool cfg_menuRecentFilesDefault: true
    property bool cfg_menuMediaControls: true
    property bool cfg_menuMediaControlsDefault: true
    property bool cfg_menuMute: true
    property bool cfg_menuMuteDefault: true
    property bool cfg_menuShiftItems: true
    property bool cfg_menuShiftItemsDefault: true
    property bool cfg_menuShiftForceQuit: true
    property bool cfg_menuShiftForceQuitDefault: true
    property bool cfg_menuShiftRestart: true
    property bool cfg_menuShiftRestartDefault: true
    property bool cfg_menuShiftCopy: true
    property bool cfg_menuShiftCopyDefault: true
    property bool cfg_menuShiftEditApp: true
    property bool cfg_menuShiftEditAppDefault: true
    property bool cfg_menuShiftChangeIcon: true
    property bool cfg_menuShiftChangeIconDefault: true
    property int cfg_forceQuitAnimation: 1
    property int cfg_forceQuitAnimationDefault: 1
    property int cfg_audioBadgeSize: 100
    property int cfg_audioBadgeSizeDefault: 100
    property int cfg_audioBadgeColorMode: 0
    property int cfg_audioBadgeColorModeDefault: 0
    property string cfg_audioBadgeCustomColor: "#ffffff"
    property string cfg_audioBadgeCustomColorDefault: "#ffffff"
    property bool cfg_audioBadgeBackground: false
    property bool cfg_audioBadgeBackgroundDefault: false
    property bool cfg_showBrowserHistory: false
    property bool cfg_showBrowserHistoryDefault: false
    property int cfg_browserHistoryLimit: 10
    property int cfg_browserHistoryLimitDefault: 10

    // Plasmoid context, for child pages
    readonly property int plasmoidLocation: Plasmoid.location
    readonly property int plasmoidFormFactor: Plasmoid.formFactor
    readonly property var plasmoidConfiguration: Plasmoid.configuration

    // Plasma hands every page a snapshot of all settings when it opens, and on
    // Apply writes back every cfg_ property the page has - here, all of them.
    // Settings changed outside the dialog in the meantime (pinning from the
    // panel, the "don't group" menu entries, resizing the widget) would be
    // reverted, so the ones not edited on this page follow the live value.
    property var _openedValues: ({})

    function _comparable(value): string {
        if (value !== null && typeof value === "object" && value.length !== undefined)
            return JSON.stringify(Array.from(value));
        return String(value);
    }

    function _followLiveValue(key: string): void {
        const cfgKey = "cfg_" + key;
        if (!(cfgKey in configPage))
            return;
        const live = Plasmoid.configuration[key];
        if (configPage._comparable(configPage[cfgKey]) === configPage._openedValues[key])
            configPage[cfgKey] = live;
        configPage._openedValues[key] = configPage._comparable(live);
    }

    function _snapshotOpenedValues(): void {
        const config = configPage.plasmoidConfiguration;
        for (const key of config.keys())
            configPage._openedValues[key] = configPage._comparable(config[key]);
    }

    // Opens another section of the dialog, as clicking it in the sidebar
    // does (with the dialog's own prompt for unsaved changes). The dialog
    // has no API for it: this finds the sidebar entry whose page is
    // fileName and activates it. Returns false if there's none, say in a
    // Plasma whose dialog is built differently.
    function _sectionEntry(fileName: string): var {
        let top = configPage;
        while (top.parent)
            top = top.parent;
        const stack = [top];
        while (stack.length > 0) {
            const item = stack.pop();
            const entry = item.item;
            if (entry && typeof entry === "object" && typeof item.activated === "function"
                    && String(entry.source).endsWith("/" + fileName))
                return item;
            for (const child of item.children)
                stack.push(child);
        }
        return null;
    }
    function canOpenSection(fileName: string): bool {
        return configPage._sectionEntry(fileName) !== null;
    }
    function openSection(fileName: string): bool {
        const entry = configPage._sectionEntry(fileName);
        if (!entry)
            return false;
        entry.activated();
        return true;
    }

    // The links menu in the header of every section, by the title (as Panel
    // Colorizer has it): the project's pages, bug reports, support for me
    // and my other projects.
    readonly property string _repo: "https://github.com/daydve/FancyTasksNG"
    actions: [
        Kirigami.Action {
            icon.name: "application-menu"
            text: Wrappers.i18n("Links")
            displayHint: Kirigami.DisplayHint.IconOnly
            tooltip: Wrappers.i18n("Links: the project on GitHub, bug reports, support for me")

            Kirigami.Action {
                icon.source: Qt.resolvedUrl("../icons/github.svg")
                icon.color: Kirigami.Theme.textColor
                text: Wrappers.i18n("The Project on GitHub")
                onTriggered: Qt.openUrlExternally(configPage._repo)
            }
            Kirigami.Action {
                icon.name: "get-hot-new-stuff"
                text: Wrappers.i18n("KDE Store Page")
                onTriggered: Qt.openUrlExternally("https://store.kde.org/p/2350434")
            }
            Kirigami.Action {
                icon.name: "view-calendar-list"
                text: Wrappers.i18n("List of Changes")
                onTriggered: Qt.openUrlExternally(configPage._repo + "/blob/master/CHANGELOG.md")
            }
            Kirigami.Action {
                separator: true
            }
            Kirigami.Action {
                icon.name: "tools-report-bug"
                text: Wrappers.i18n("Report a Bug")
                onTriggered: Qt.openUrlExternally(configPage._repo + "/issues/new?template=bug_report.yml")
            }
            Kirigami.Action {
                icon.name: "help-hint"
                text: Wrappers.i18n("Suggest an Improvement")
                onTriggered: Qt.openUrlExternally(configPage._repo + "/issues/new?template=feature_request.yml")
            }
            Kirigami.Action {
                separator: true
            }
            Kirigami.Action {
                icon.name: "help-donate"
                text: Wrappers.i18n("Support Me")
                Kirigami.Action {
                    icon.source: Qt.resolvedUrl("../icons/kofi.svg")
                    icon.color: Kirigami.Theme.textColor
                    text: "Ko-fi"
                    onTriggered: Qt.openUrlExternally("https://ko-fi.com/daydve")
                }
                Kirigami.Action {
                    icon.source: Qt.resolvedUrl("../icons/paypal.svg")
                    icon.color: Kirigami.Theme.textColor
                    text: "PayPal"
                    onTriggered: Qt.openUrlExternally("https://paypal.me/DayDveMoney")
                }
            }
            Kirigami.Action {
                icon.name: "starred"
                text: Wrappers.i18n("My Other Projects")
                Kirigami.Action {
                    text: Wrappers.i18nc("A project and what it is", "MyFox ‒ a layer over Firefox that deeply reworks its interface and settings")
                    onTriggered: Qt.openUrlExternally("https://myfox.in")
                }
                Kirigami.Action {
                    text: Wrappers.i18nc("A project and what it is", "ntrcn ‒ fixes text typed in the wrong keyboard layout")
                    onTriggered: Qt.openUrlExternally("https://github.com/DayDve/ntrcn")
                }
                Kirigami.Action {
                    text: Wrappers.i18nc("A project and what it is", "apt-repo ‒ an apt repository with software missing from the standard ones")
                    onTriggered: Qt.openUrlExternally("https://github.com/DayDve/apt-repo")
                }
                Kirigami.Action {
                    text: Wrappers.i18nc("A project and what it is", "prokrastinate ‒ deferred file operations in Dolphin")
                    onTriggered: Qt.openUrlExternally("https://github.com/DayDve/prokrastinate")
                }
            }
        }
    ]

    // The sidebar is narrow and wraps long words mid-word, so its entries
    // use short names (config.qml); a page shows its full name as its title.
    property string fullTitle
    // What the section is for, in a line under its title.
    property string description
    Component.onCompleted: {
        if (configPage.fullTitle !== "")
            configPage.title = configPage.fullTitle;
        configPage._snapshotOpenedValues();
    }

    // Changes written from QML (the widget itself) arrive here right away.
    Connections {
        target: Plasmoid.configuration
        function onValueChanged(key: string, value: var): void {
            configPage._followLiveValue(key);
        }
    }

    // Called by the config dialog right before it writes the cfg_ properties
    // back. Also covers changes that bypass onValueChanged (the containment
    // writes length/expanding from C++).
    function saveConfig(): void {
        for (const key of configPage.plasmoidConfiguration.keys())
            configPage._followLiveValue(key);
        // What's on the page has just become the saved state.
        Qt.callLater(configPage._snapshotOpenedValues);
    }
}
