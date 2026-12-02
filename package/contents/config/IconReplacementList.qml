/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.iconthemes as KIconThemes
import QtQuick.Dialogs

import "../ui/code/singletones"
import "../ui/code/tools.js" as TaskTools

// Icon replacements (Task Styling): the pinned apps, the running ones and
// the other replaced apps, each with its own icon and its replacement, set
// with a click, removed with ×. Keys as in TaskTools.iconReplacementKey().
ColumnLayout {
    id: list

    // The settings page: cfg_iconReplacements, cfg_launchers.
    required property var page

    Layout.fillWidth: true
    // As wide as the panels get (a layout works out its own implicit width
    // from the rows, too narrow here).
    Layout.preferredWidth: Kirigami.Units.gridUnit * 40
    Layout.maximumWidth: Kirigami.Units.gridUnit * 40
    spacing: Kirigami.Units.largeSpacing

    readonly property var replacements: TaskTools.parseIconReplacements(list.page.cfg_iconReplacements)

    function setReplacement(key: string, icon: string): void {
        const map = Object.assign({}, list.replacements);
        if (icon)
            map[key] = icon;
        else
            delete map[key];
        list.page.cfg_iconReplacements = Object.keys(map).length > 0 ? JSON.stringify(map) : "";
    }

    // "applications:<id>" -> {name, icon}, for the replaced apps that are
    // neither pinned nor running; and the apps shown in menus, for "Add
    // Replacement…".
    property var apps: ({})
    property var appList: []
    Component.onCompleted: DesktopActionsManager.listApps(apps => {
        const map = {};
        const shown = [];
        for (const app of apps) {
            const key = "applications:" + app.id;
            map[key] = { name: app.name, icon: app.icon };
            if (app.display)
                shown.push({ key: key, name: app.name, icon: app.icon, search: (app.name + " " + app.id + " " + app.keywords.join(" ")).toLowerCase() });
        }
        list.apps = map;
        list.appList = shown;
    })

    // The pinned apps (a default app's launcher resolves to the app it
    // opens now) and every window, one row each.
    TaskManager.TasksModel {
        id: tasksModel
        launcherList: list.page.cfg_launchers
        separateLaunchers: true
        hideActivatedLaunchers: false
        groupMode: TaskManager.TasksModel.GroupDisabled
    }
    component Entry: QtObject {
        required property var model
        readonly property string key: TaskTools.iconReplacementKey(model)
        readonly property bool isLauncher: model.IsLauncher === true
        readonly property bool isWindow: model.IsWindow === true
        readonly property string name: String(model.AppName || model.display || "")
        readonly property var icon: model.decoration
        onKeyChanged: rebuild.restart()
        onNameChanged: rebuild.restart()
    }
    Instantiator {
        id: tasks
        model: tasksModel
        delegate: Entry {}
        onObjectAdded: rebuild.restart()
        onObjectRemoved: rebuild.restart()
    }
    Timer {
        id: rebuild
        interval: 0
        onTriggered: list.buildRows()
    }
    onReplacementsChanged: rebuild.restart()
    onAppsChanged: rebuild.restart()

    function classLabel(key: string): string {
        return key.startsWith("wmclass:") ? Wrappers.i18nc("%1 is a window class", "window class: %1", key.substring(8)) : "";
    }

    // [{ section ("pinned", "running", "others"), key, name, sub, icon,
    // running }], in groups.
    property var rows: []
    function buildRows(): void {
        const objects = [];
        for (let i = 0; i < tasks.count; i++) {
            const object = tasks.objectAt(i) as Entry;
            if (object && object.key)
                objects.push(object);
        }
        const windowKeys = new Set(objects.filter(o => o.isWindow).map(o => o.key));
        const rows = [];
        const seen = new Set();
        const add = (section, object, running) => {
            seen.add(object.key);
            rows.push({ section: section, key: object.key, name: object.name || object.key,
                        sub: list.classLabel(object.key), icon: object.icon, running: running });
        };
        for (const object of objects) {
            if (object.isLauncher && !seen.has(object.key))
                add("pinned", object, windowKeys.has(object.key));
        }
        // Not Plasma's own windows (this settings window, for one): a
        // replacement set from a task's Shift menu shows under Others.
        for (const object of objects) {
            if (object.isWindow && !seen.has(object.key) && object.key !== "applications:org.kde.plasmashell.desktop")
                add("running", object, false);
        }
        for (const key of Object.keys(list.replacements)) {
            if (seen.has(key))
                continue;
            const app = list.apps[key];
            rows.push({ section: "others", key: key,
                        name: app ? app.name : key.replace(/^(applications:|wmclass:)/, ""),
                        sub: list.classLabel(key), icon: app ? app.icon : "application-x-executable", running: false });
        }
        list.rows = rows;
    }

    KIconThemes.IconDialog {
        id: iconDialog
        property string key
        onAccepted: {
            const key = iconDialog.key;
            const name = iconDialog.iconName;
            if (!name)
                return;
            if (name.startsWith("/"))
                DesktopActionsManager.storeIcon(name, url => list.setReplacement(key, url || "file://" + name));
            else
                list.setReplacement(key, name);
        }
    }
    function pickIcon(key: string): void {
        iconDialog.key = key;
        iconDialog.open();
    }

    // The buttons go on to a next line when the row is too narrow.
    WrapRow {
        Layout.maximumWidth: Kirigami.Units.gridUnit * 40
        Layout.alignment: Qt.AlignHCenter
        Button {
            icon.name: "list-add"
            text: Wrappers.i18n("Add Replacement…")
            onClicked: {
                appSearch.text = "";
                appSearch.open();
            }
        }
        Button {
            icon.name: "document-import"
            text: Wrappers.i18nc("Import icon replacements", "Import…")
            onClicked: importFileDialog.open()
        }
        Button {
            enabled: Object.keys(list.replacements).length > 0
            icon.name: "document-export"
            text: Wrappers.i18nc("Export icon replacements", "Export…")
            onClicked: exportFileDialog.open()
        }
        Button {
            visible: Object.keys(list.replacements).length > 0
            icon.name: "edit-clear-all"
            text: Wrappers.i18n("Remove All Replacements")
            onClicked: removeAllPrompt.open()
        }
    }

    Label {
        id: status
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 40
        Layout.alignment: Qt.AlignHCenter
        visible: text !== ""
        wrapMode: Text.WordWrap
        property bool error: false
        color: error ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
        function show(message: string, isError: bool): void {
            status.text = message;
            status.error = isError;
        }
    }

    // Export and import of the replacements alone: a zip with their icons,
    // as the settings export makes (the helper puts the files in).
    function localPath(fileUrl: var): string {
        return decodeURIComponent(fileUrl.toString().replace(/^file:\/\//, ""));
    }
    FileDialog {
        id: exportFileDialog
        title: Wrappers.i18n("Export Icon Replacements")
        fileMode: FileDialog.SaveFile
        nameFilters: [Wrappers.i18n("Icon replacements (*.zip)")]
        defaultSuffix: "zip"
        onAccepted: {
            const payload = { app: "io.github.daydve.fancytasksng", version: 2,
                              settings: { iconReplacements: list.page.cfg_iconReplacements } };
            status.show("", false);
            DesktopActionsManager.exportConfig(list.localPath(selectedFile), JSON.stringify(payload), result => {
                if (result === "OK")
                    status.show(Wrappers.i18n("Icon replacements exported."), false);
                else
                    status.show(Wrappers.i18n("Failed to export the icon replacements."), true);
            });
        }
    }
    FileDialog {
        id: importFileDialog
        title: Wrappers.i18n("Import Icon Replacements")
        fileMode: FileDialog.OpenFile
        nameFilters: [Wrappers.i18n("Icon replacements or Fancy Tasks NG settings (*.zip)")]
        onAccepted: {
            status.show("", false);
            const path = list.localPath(selectedFile);
            DesktopActionsManager.importConfig(path, text => {
                let count = 0;
                try {
                    const payload = JSON.parse(text);
                    if (payload.app === "io.github.daydve.fancytasksng" && payload.settings)
                        count = Object.keys(JSON.parse(payload.settings.iconReplacements || "{}")).length;
                } catch (e) {
                    count = 0;
                }
                if (count === 0) {
                    status.show(Wrappers.i18n("There are no icon replacements in this file."), true);
                    return;
                }
                importPrompt.path = path;
                importPrompt.count = count;
                importPrompt.open();
            });
        }
    }
    Kirigami.Dialog {
        id: importPrompt
        property string path
        property int count
        title: Wrappers.i18np("Import %1 Icon Replacement", "Import %1 Icon Replacements", importPrompt.count)
        padding: Kirigami.Units.largeSpacing
        standardButtons: Kirigami.Dialog.Cancel
        customFooterActions: [
            Kirigami.Action {
                text: Wrappers.i18nc("Import icon replacements", "Import")
                icon.name: "document-import"
                onTriggered: {
                    const add = importOptions.addToCurrent;
                    DesktopActionsManager.importIcons(importPrompt.path, importOptions.themeMode, text => {
                        let map;
                        try {
                            map = JSON.parse(text);
                        } catch (e) {
                            status.show(Wrappers.i18n("Failed to import the icon replacements."), true);
                            return;
                        }
                        const merged = add ? Object.assign({}, list.replacements, map) : map;
                        list.page.cfg_iconReplacements = Object.keys(merged).length > 0 ? JSON.stringify(merged) : "";
                        status.show(Wrappers.i18n("Icon replacements imported. Click Apply to save the changes."), false);
                    });
                    importPrompt.close();
                }
            }
        ]
        IconImportOptions {
            id: importOptions
        }
    }

    // Any installed app, for one neither pinned nor running.
    Kirigami.SearchDialog {
        id: appSearch
        searchFieldPlaceholderText: Wrappers.i18n("Search…")
        model: {
            const text = appSearch.text.trim().toLowerCase();
            return text ? list.appList.filter(app => app.search.includes(text)) : list.appList;
        }
        delegate: ItemDelegate {
            required property var modelData
            width: ListView.view.width
            icon.name: typeof modelData.icon === "string" ? modelData.icon : ""
            text: modelData.name
            onClicked: {
                appSearch.close();
                list.pickIcon(modelData.key);
            }
        }
    }

    Kirigami.PromptDialog {
        id: removeAllPrompt
        title: Wrappers.i18n("Remove All Replacements")
        subtitle: Wrappers.i18np("Remove %1 icon replacement?", "Remove all %1 icon replacements?", Object.keys(list.replacements).length)
        standardButtons: Kirigami.Dialog.Cancel
        customFooterActions: [
            Kirigami.Action {
                text: Wrappers.i18nc("Remove all icon replacements", "Remove")
                icon.name: "edit-clear-all"
                onTriggered: {
                    list.page.cfg_iconReplacements = "";
                    removeAllPrompt.close();
                }
            }
        ]
    }

    // Pinned and running side by side, the others below them, each on a
    // panel of its own (as on Quick Setup); an empty group isn't shown.
    // One under the other when the two don't fit side by side.
    GridLayout {
        id: sideGroups
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 40
        Layout.alignment: Qt.AlignHCenter
        columns: {
            const shown = sideGroups.children.filter(group => group.visible);
            return shown.length > 1 && sideGroups.width >= shown[0].implicitWidth + shown[1].implicitWidth + columnSpacing ? 2 : 1;
        }
        columnSpacing: Kirigami.Units.largeSpacing
        rowSpacing: Kirigami.Units.largeSpacing
        Group {
            section: "pinned"
            title: Wrappers.i18nc("Icon replacements group", "Pinned")
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 1
        }
        Group {
            section: "running"
            title: Wrappers.i18nc("Icon replacements group", "Running")
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 1
        }
    }
    Group {
        section: "others"
        title: Wrappers.i18nc("Icon replacements group", "Others")
    }

    component Group: ConfigPanel {
        id: group
        property string section
        property string title
        readonly property var rows: list.rows.filter(row => row.section === group.section)
        visible: rows.length > 0
        Kirigami.Heading {
            level: 4
            type: Kirigami.Heading.Type.Primary
            text: group.title
        }
        Repeater {
            model: group.rows
            Row {}
        }
    }

    component Row: RowLayout {
        id: row
        required property var modelData
        readonly property string replacement: list.replacements[row.modelData.key] || ""
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        // The key, for two rows that look the same.
        HoverHandler { id: rowHover }
        ToolTip.text: row.modelData.key
        ToolTip.visible: rowHover.hovered
        ToolTip.delay: Kirigami.Units.toolTipDelay

        // A column of its own for the running dot, so the icons stay in line.
        Item {
            implicitWidth: Kirigami.Units.smallSpacing * 2
            implicitHeight: Kirigami.Units.smallSpacing * 2
            Rectangle {
                visible: row.modelData.running
                anchors.centerIn: parent
                width: Math.round(Kirigami.Units.smallSpacing * 1.5)
                height: width
                radius: width / 2
                color: Kirigami.Theme.textColor
            }
        }
        Kirigami.Icon {
            implicitWidth: Kirigami.Units.iconSizes.medium
            implicitHeight: Kirigami.Units.iconSizes.medium
            source: row.modelData.icon
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Label {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: row.modelData.name
            }
            Label {
                visible: row.modelData.sub !== ""
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: row.modelData.sub
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
        }
        Kirigami.Icon {
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
            source: "go-next-symbolic"
            opacity: 0.6
        }
        Button {
            flat: true
            implicitWidth: Kirigami.Units.iconSizes.medium + Kirigami.Units.largeSpacing
            implicitHeight: implicitWidth
            icon.name: row.replacement !== "" ? "" : "list-add"
            display: AbstractButton.IconOnly
            text: row.replacement !== "" ? Wrappers.i18n("Change Icon…") : Wrappers.i18n("Add Replacement…")
            ToolTip.text: text
            ToolTip.visible: hovered
            ToolTip.delay: Kirigami.Units.toolTipDelay
            onClicked: list.pickIcon(row.modelData.key)
            Kirigami.Icon {
                visible: row.replacement !== ""
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.medium
                height: width
                source: row.replacement
            }
        }
        ToolButton {
            opacity: row.replacement !== "" ? 1 : 0
            enabled: row.replacement !== ""
            icon.name: "edit-delete-remove"
            display: AbstractButton.IconOnly
            text: Wrappers.i18n("Remove Replacement")
            ToolTip.text: text
            ToolTip.visible: hovered
            ToolTip.delay: Kirigami.Units.toolTipDelay
            onClicked: list.setReplacement(row.modelData.key, "")
        }
    }
}
