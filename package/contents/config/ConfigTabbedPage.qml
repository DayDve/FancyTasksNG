/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

import "sectionrequest.js" as SectionRequest

// A settings section split into tabs: the Live Preview, then the options
// that apply to the whole section (header), then a tab bar over a
// scrollable form. Content declared inside an instance must be ConfigTab
// items; each becomes a tab.
ColumnLayout {
    id: tabbedPage

    required property var cfg_page
    property bool showPreview: true
    // The tab's options on a panel. Off for pages that lay out panels of
    // their own.
    property bool framed: true
    readonly property bool currentTabFramed: {
        const tab = tabColumn.children[tabbedPage.currentTab];
        return !tab || tab.framed !== false;
    }
    // A form above the tab bar, for the options of the whole section.
    property Component header: null
    default property alias tabs: tabColumn.data
    property int currentTab: 0

    anchors.fill: parent
    spacing: Kirigami.Units.largeSpacing

    // Inactive tabs stay visible, just transparent and disabled: a hidden
    // form isn't laid out, and text that wraps (InlineMessage) keeps the
    // height it measured at zero width when its tab is shown.
    function _syncTabs(): void {
        const tabs = tabColumn.children;
        for (let i = 0; i < tabs.length; ++i)
            tabs[i].current = i === tabbedPage.currentTab;
        scrollView.scrollToTop();
    }
    readonly property ConfigTab _currentTabItem: tabColumn.children[tabbedPage.currentTab] as ConfigTab
    // Only pages with tabs that can be greyed out reserve a line for why.
    readonly property bool _hasUnavailableTabs: {
        for (const tab of tabColumn.children) {
            if ((tab as ConfigTab).unavailableReason !== "")
                return true;
        }
        return false;
    }
    onCurrentTabChanged: _syncTabs()
    Component.onCompleted: {
        // Opened from a link to one of its tabs.
        const requested = SectionRequest.take();
        if (requested >= 0 && requested < tabColumn.children.length)
            tabbedPage.currentTab = requested;
        _syncTabs();
    }


    LivePreview {
        cfg_page: tabbedPage.cfg_page
        location: tabbedPage.cfg_page.plasmoidLocation
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.gridUnit
        Layout.rightMargin: Kirigami.Units.gridUnit
        visible: tabbedPage.showPreview && tabbedPage.cfg_page.plasmoidLocation !== PlasmaCore.Types.Floating
    }

    // What the section is for, under the Live Preview, as an information message.
    Kirigami.InlineMessage {
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.gridUnit
        Layout.rightMargin: Kirigami.Units.gridUnit
        type: Kirigami.MessageType.Information
        text: tabbedPage.cfg_page.description ?? ""
        visible: text !== ""
    }

    // With a single framed tab, the options of the whole section go on its
    // panel, first: two panels would split one group of options in two.
    readonly property bool _headerOnTab: header !== null && tabActions.count === 1 && framed && currentTabFramed

    // The options of the whole section, on their own panel.
    ConfigPanel {
        Layout.leftMargin: Kirigami.Units.gridUnit
        Layout.rightMargin: Kirigami.Units.gridUnit
        visible: tabbedPage.header !== null && !tabbedPage._headerOnTab

        Loader {
            id: headerLoader
            Layout.preferredWidth: (item as Item)?.implicitWidth ?? 0
            Layout.maximumWidth: parent.width
            active: tabbedPage.header !== null && !tabbedPage._headerOnTab
            sourceComponent: tabbedPage.header
        }
    }

    Instantiator {
        id: tabActions
        model: tabColumn.children.length
        delegate: Kirigami.Action {
            required property int index
            readonly property ConfigTab tab: tabColumn.children[index] as ConfigTab
            text: tab ? tab.title : ""
            icon.name: tab ? tab.iconName : ""
            // Icons only: the title shows on hover.
            tooltip: tabBar.iconsOnly ? text : ""
            checked: tabbedPage.currentTab === index
            onTriggered: tabbedPage.currentTab = index
        }
    }

    FontMetrics {
        id: tabFontMetrics
        font: Kirigami.Theme.defaultFont
    }

    Kirigami.NavigationTabBar {
        id: tabBar
        Layout.fillWidth: true
        visible: tabActions.count > 1
        maximumContentWidth: Kirigami.Units.gridUnit * 8 * Math.max(tabActions.count, 3)
        // The tabs come once the tab button is set below, so they're made
        // only once: replacing made ones unchecks them all.
        property bool _buttonSet: false
        actions: {
            if (!_buttonSet)
                return [];
            const list = [];
            for (let i = 0; i < tabActions.count; ++i)
                list.push(tabActions.objectAt(i));
            return list;
        }

        // The narrowest a tab can be with no word of its title broken:
        // the longest word, plus the button's padding and insets.
        function minimumTabWidth(title: string): real {
            let widest = 0;
            for (const word of title.split(/\s+/))
                widest = Math.max(widest, tabFontMetrics.advanceWidth(word));
            return Math.ceil(widest) + Kirigami.Units.smallSpacing * 4 + 2;
        }
        readonly property real minimumTitlesWidth: {
            let sum = 0;
            for (let i = 0; i < tabActions.count; ++i) {
                const action = tabActions.objectAt(i) as Kirigami.Action;
                sum += action ? minimumTabWidth(action.text) : 0;
            }
            return sum;
        }
        // No room for whole words even with each tab at its narrowest.
        readonly property bool iconsOnly: contentItem.width > 0 && minimumTitlesWidth > contentItem.width

        // Equal tabs when the titles fit; when they don't, a tab with a
        // long word takes the room it needs from the others, so no word is
        // split across lines. Only where Kirigami lets the tab button be
        // replaced (since 6.23); elsewhere the tabs stay equal.
        Component.onCompleted: {
            if ("delegate" in tabBar)
                tabBar.delegate = tabButtonComponent;
            _buttonSet = true;
        }
    }

    Component {
        id: tabButtonComponent
        Kirigami.NavigationTabButton {
            required property QQC2.Action modelData
            parent: tabBar.contentItem
            action: modelData
            // As Kirigami's own: a tab set by its action stays checkable.
            onActionChanged: action.checkable = true
            display: tabBar.iconsOnly ? QQC2.AbstractButton.IconOnly : QQC2.AbstractButton.TextUnderIcon
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: tabBar.buttonWidth
            Layout.minimumWidth: tabBar.iconsOnly ? 0 : tabBar.minimumTabWidth(text)
            Layout.maximumWidth: Math.max(tabBar.buttonWidth, Layout.minimumWidth)
        }
    }

    // Why the current tab is greyed out. It keeps its place when there's
    // nothing to say, so the form under it doesn't jump.
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        // Not with the section's options on the tab: what greys it out is
        // right above it.
        visible: tabbedPage._hasUnavailableTabs && !tabbedPage._headerOnTab
        opacity: !!tabbedPage._currentTabItem && !tabbedPage._currentTabItem.available ? 1 : 0
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Icon {
            source: "dialog-information"
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
        }
        QQC2.Label {
            text: tabbedPage._currentTabItem ? tabbedPage._currentTabItem.unavailableReason : ""
        }
    }

    ConfigScrollView {
        id: scrollView
        cfg_page: tabbedPage.cfg_page

        // The tabs sit on a panel. They're stacked; the stack is as tall
        // as the current one.
        ConfigPanel {
            id: panel
            framed: tabbedPage.framed && tabbedPage.currentTabFramed
            width: Math.min(parent.width - Kirigami.Units.gridUnit * 2, maxWidth)
            x: Math.round((parent.width - width) / 2)

            Loader {
                Layout.preferredWidth: (item as Item)?.implicitWidth ?? 0
                Layout.maximumWidth: parent.width
                visible: active
                active: tabbedPage._headerOnTab
                sourceComponent: tabbedPage.header
            }

            Item {
                id: tabColumn
                Layout.fillWidth: true
                implicitHeight: {
                    const tab = children[tabbedPage.currentTab];
                    return tab ? tab.implicitHeight : 0;
                }
                // A form centers its rows in its width; as wide as its rows,
                // it stays at the left edge. Unframed, it takes the width.
                function fit(): void {
                    for (const tab of children)
                        tab.width = Qt.binding(() => tabbedPage.framed && tab.framed ? Math.min(tabColumn.width, tab.implicitWidth) : tabColumn.width);
                }
                onChildrenChanged: fit()
            }
        }
    }
}
