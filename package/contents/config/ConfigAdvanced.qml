/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import QtCore
import org.kde.plasma.plasma5support as Plasma5Support

import "../ui/code/singletones"

ConfigPage {
    id: advancedPage
    description: Wrappers.i18nc("A settings section's description", "Everything that fits in no other section.")
    ConfigTabbedPage {
        cfg_page: advancedPage

        ConfigTab {
            framed: false
            wideMode: true

            // A file with the settings of this widget, to keep or to move
            // to another widget.
            ConfigPanel {
                Kirigami.FormData.isSection: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18n("Export and Import Settings")
                }
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Button {
                        text: Wrappers.i18n("Export Settings…")
                        icon.name: "document-export"
                        onClicked: exportFileDialog.open()
                    }
                    Button {
                        text: Wrappers.i18n("Import Settings…")
                        icon.name: "document-import"
                        onClicked: importFileDialog.open()
                    }
                }
                Label {
                    id: configIoStatusLabel
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    visible: text.length > 0
                    color: configIoIsError ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor

                    property bool configIoIsError: false
                }
            }

            ConfigPanel {
                Kirigami.FormData.isSection: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18n("Reset Settings")
                }
                Button {
                    text: Wrappers.i18n("Reset All Settings…")
                    icon.name: "edit-reset"
                    onClicked: resetDialog.open()
                }
                // In red, as the section descriptions are in blue: Apply
                // makes it final.
                Kirigami.InlineMessage {
                    id: resetStatusLabel
                    Layout.fillWidth: true
                    type: Kirigami.MessageType.Error
                    visible: text.length > 0
                }
            }

            // When something stops working: restart what serves it, or
            // save a report to send.
            ConfigPanel {
                Kirigami.FormData.isSection: true
                // A form gives a row its implicit width, too narrow here.
                Layout.preferredWidth: Kirigami.Units.gridUnit * 40
                Kirigami.Heading {
                    level: 4
                    type: Kirigami.Heading.Type.Primary
                    text: Wrappers.i18n("Troubleshooting")
                }
                RowLayout {
                    Button {
                        text: Wrappers.i18n("Restart the Background Service")
                        icon.name: "view-refresh"
                        onClicked: {
                            DesktopActionsManager.restartHelper();
                            serviceStatus.text = Wrappers.i18n("Background service restarted.");
                        }
                    }
                    ConfigHint {
                        info: Wrappers.i18n("It serves the app actions in the menus, recent files, notification counts and the widget's keyboard shortcuts. Restart it when one of them stops working.")
                    }
                }
                Label {
                    id: serviceStatus
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    visible: text.length > 0
                }
                RowLayout {
                    Button {
                        enabled: !advancedPage.reportRunning
                        text: Wrappers.i18n("Save Report for the Developers…")
                        icon.name: "document-save"
                        onClicked: reportFileDialog.open()
                    }
                    ConfigHint {
                        info: Wrappers.i18n("A report to attach to a bug report: the versions of Plasma and the widget, the widget's settings and its errors from the log. User and computer names are masked.")
                    }
                }
                RowLayout {
                    visible: reportStatus.text.length > 0
                    Label {
                        id: reportStatus
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        property bool error: false
                        color: error ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                    }
                    Button {
                        visible: advancedPage.reportPath !== "" && !reportStatus.error && !advancedPage.reportRunning
                        text: Wrappers.i18n("Open Folder")
                        icon.name: "folder-open"
                        onClicked: Qt.openUrlExternally("file://" + advancedPage.reportPath.replace(/\/[^\/]*$/, ""))
                    }
                }
            }

            FileDialog {
                id: reportFileDialog
                title: Wrappers.i18n("Save Report for the Developers")
                fileMode: FileDialog.SaveFile
                nameFilters: [Wrappers.i18n("Text files (*.txt)")]
                defaultSuffix: "txt"
                currentFolder: StandardPaths.writableLocation(StandardPaths.HomeLocation)
                selectedFile: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/fancytasks-diag.txt"
                onAccepted: advancedPage.saveReport(reportFileDialog.selectedFile)
            }

            FileDialog {
                id: exportFileDialog
                title: Wrappers.i18n("Export Fancy Tasks NG Settings")
                fileMode: FileDialog.SaveFile
                // A zip: the settings and the icons of the icon replacements.
                nameFilters: [Wrappers.i18n("Fancy Tasks NG settings (*.zip)")]
                defaultSuffix: "zip"
                onAccepted: advancedPage.exportConfig(exportFileDialog.selectedFile)
            }

            FileDialog {
                id: importFileDialog
                title: Wrappers.i18n("Import Fancy Tasks NG Settings")
                fileMode: FileDialog.OpenFile
                // .json: exported before the icons came along.
                nameFilters: [Wrappers.i18n("Fancy Tasks NG settings (*.zip *.json)")]
                onAccepted: advancedPage.importConfig(importFileDialog.selectedFile)
            }
        }
    }

    readonly property string configAppId: "io.github.daydve.fancytasksng"

    // The diagnostics report: tools/diag.sh, copied into the package by the
    // build scripts, run on the chosen file.
    property string reportPath: ""
    readonly property bool reportRunning: reportRunner.connectedSources.length > 0
    function saveReport(fileUrl: url): void {
        advancedPage.reportPath = advancedPage.toLocalPath(fileUrl);
        const script = Qt.resolvedUrl("../ui/code/diag.sh").toString().replace(/^file:\/\//, "");
        const quote = text => "'" + text.replace(/'/g, "'\\''") + "'";
        reportStatus.error = false;
        reportStatus.text = Wrappers.i18n("Collecting the report…");
        reportRunner.connectSource("bash " + quote(decodeURIComponent(script)) + " " + quote(advancedPage.reportPath));
    }
    Plasma5Support.DataSource {
        id: reportRunner
        engine: "executable"
        onNewData: (source, data) => {
            reportRunner.disconnectSource(source);
            reportStatus.error = data["exit code"] !== 0;
            reportStatus.text = reportStatus.error ? Wrappers.i18n("Failed to save the report.")
                : Wrappers.i18n("Report saved: %1", advancedPage.reportPath);
        }
    }

    function toLocalPath(fileUrl) {
        // File dialogs return percent-encoded URLs ("My%20Files", Cyrillic).
        return decodeURIComponent(fileUrl.toString().replace(/^file:\/\//, ""));
    }

    function showConfigIoStatus(text, isError) {
        configIoStatusLabel.text = text;
        configIoStatusLabel.configIoIsError = isError;
    }

    function collectConfigForExport() {
        const settings = {};
        const keys = Object.keys(advancedPage.plasmoidConfiguration);
        for (const key of keys) {
            if (key === "expanding" || key === "length") continue;
            const propName = "cfg_" + key;
            if (!(propName in advancedPage)) continue;
            settings[key] = advancedPage[propName];
        }
        // 2: exported as a zip with the icons of the icon replacements (the
        // helper adds them); 1, a plain .json, is still imported.
        return { app: advancedPage.configAppId, version: 2, settings: settings };
    }

    function exportConfig(fileUrl) {
        const path = advancedPage.toLocalPath(fileUrl);
        const payload = JSON.stringify(advancedPage.collectConfigForExport(), null, 2);
        configIoStatusLabel.text = "";
        DesktopActionsManager.exportConfig(path, payload, (result) => {
            if (result === "OK") {
                advancedPage.showConfigIoStatus(Wrappers.i18n("Settings exported."), false);
            } else {
                advancedPage.showConfigIoStatus(Wrappers.i18n("Failed to export the settings."), true);
            }
        });
    }

    function importConfig(fileUrl) {
        const path = advancedPage.toLocalPath(fileUrl);
        configIoStatusLabel.text = "";
        DesktopActionsManager.importConfig(path, (result) => {
            if (result.startsWith("ERROR:")) {
                advancedPage.showConfigIoStatus(Wrappers.i18n("Failed to read the file."), true);
                return;
            }
            let parsed;
            try {
                parsed = JSON.parse(result);
            } catch (e) {
                parsed = null;
            }
            if (!parsed || parsed.app !== advancedPage.configAppId || typeof parsed.settings !== "object") {
                advancedPage.showConfigIoStatus(Wrappers.i18n("The file has no Fancy Tasks NG settings."), true);
                return;
            }
            DesktopActionsManager.settingsSections(sections => importDialog.ask(path, parsed, sections));
        });
    }

    // The sections as the sidebar names them, the icon replacements apart.
    readonly property var sectionNames: ({
        ConfigLayout: Wrappers.i18nc("Short section name in the settings sidebar", "Task Layout"),
        ConfigTaskStyle: Wrappers.i18nc("Short section name in the settings sidebar", "Task Styling"),
        ConfigWindowIndicators: Wrappers.i18nc("Short section name in the settings sidebar", "Window Indicators"),
        ConfigAppSignals: Wrappers.i18nc("Short section name in the settings sidebar", "App Signals"),
        ConfigTaskList: Wrappers.i18nc("Short section name in the settings sidebar", "Task List"),
        ConfigTaskActions: Wrappers.i18nc("Short section name in the settings sidebar", "Task Actions"),
        ConfigTooltips: Wrappers.i18nc("Short section name in the settings sidebar", "Task Tooltips"),
        ConfigContextMenu: Wrappers.i18nc("Short section name in the settings sidebar", "Context Menu"),
        ConfigAdvanced: Wrappers.i18n("Advanced"),
        ConfigPinnedApps: Wrappers.i18nc("Short section name in the settings sidebar", "Pinned Applications"),
        iconReplacements: Wrappers.i18n("Icon Replacements")
    })

    // What to import: the sections the file has settings of, each with a
    // checkbox; for the icon replacements, how their icons come in.
    Kirigami.Dialog {
        id: importDialog
        property string path
        property var payload: null
        property var keySections: ({})
        // [{ page, name, count, checked }]
        property var entries: []

        function ask(path: string, payload: var, sections: var): void {
            importDialog.path = path;
            importDialog.payload = payload;
            importDialog.keySections = sections.keys || {};
            const counts = {};
            for (const key of Object.keys(payload.settings)) {
                if (key === "expanding" || key === "length" || !(("cfg_" + key) in advancedPage))
                    continue;
                if (key === "iconReplacements") {
                    const n = Object.keys(JSON.parse(payload.settings[key] || "{}")).length;
                    if (n > 0)
                        counts.iconReplacements = n;
                    continue;
                }
                const page = importDialog.keySections[key] || "ConfigAdvanced";
                counts[page] = (counts[page] || 0) + 1;
            }
            const order = (sections.pages || []).length > 0 ? sections.pages : Object.keys(advancedPage.sectionNames);
            importDialog.entries = order.filter(page => counts[page] > 0)
                .map(page => ({ page: page, name: advancedPage.sectionNames[page] || page, count: counts[page], checked: true }));
            importDialog.open();
        }
        function isChecked(page: string): bool {
            return importDialog.entries.some(entry => entry.page === page && entry.checked);
        }

        title: Wrappers.i18n("Import Settings")
        padding: Kirigami.Units.largeSpacing
        standardButtons: Kirigami.Dialog.Cancel
        customFooterActions: [
            Kirigami.Action {
                text: Wrappers.i18nc("Import the chosen settings", "Import")
                icon.name: "document-import"
                enabled: importDialog.entries.some(entry => entry.checked)
                onTriggered: {
                    advancedPage.applyImport();
                    importDialog.close();
                }
            }
        ]

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing
            Label {
                text: Wrappers.i18n("Import from this file:")
            }
            Repeater {
                model: importDialog.entries
                CheckBox {
                    required property var modelData
                    required property int index
                    text: modelData.page === "iconReplacements"
                        ? Wrappers.i18np("%2 (%1 app)", "%2 (%1 apps)", modelData.count, modelData.name)
                        : modelData.name
                    checked: modelData.checked
                    onToggled: {
                        const entries = importDialog.entries.slice();
                        entries[index] = Object.assign({}, entries[index], { checked: checked });
                        importDialog.entries = entries;
                    }
                }
            }
            IconImportOptions {
                id: iconImportOptions
                visible: importDialog.isChecked("iconReplacements")
                Layout.leftMargin: Kirigami.Units.gridUnit
            }
        }
    }

    // Every setting back to its default; the pinned apps and the icon
    // replacements only when asked, they're the user's own lists. Saved on
    // Apply, as an import is.
    Kirigami.PromptDialog {
        id: resetDialog
        readonly property bool hasOwnLaunchers: JSON.stringify(advancedPage.cfg_launchers) !== JSON.stringify(advancedPage.cfg_launchersDefault)
        readonly property bool hasReplacements: advancedPage.cfg_iconReplacements !== ""

        title: Wrappers.i18n("Reset All Settings")
        padding: Kirigami.Units.largeSpacing
        subtitle: Wrappers.i18n("All settings of this widget go back to their default values.")
        standardButtons: Kirigami.Dialog.Cancel
        customFooterActions: [
            Kirigami.Action {
                text: Wrappers.i18nc("Reset all settings", "Reset")
                icon.name: "edit-reset"
                onTriggered: {
                    advancedPage.resetAll(resetLaunchers.visible && resetLaunchers.checked,
                                          resetReplacements.visible && resetReplacements.checked);
                    resetDialog.close();
                }
            }
        ]
        onOpened: {
            resetLaunchers.checked = false;
            resetReplacements.checked = false;
        }

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing
            CheckBox {
                id: resetLaunchers
                visible: resetDialog.hasOwnLaunchers
                text: Wrappers.i18n("Also reset the pinned apps to the default ones")
            }
            CheckBox {
                id: resetReplacements
                visible: resetDialog.hasReplacements
                text: Wrappers.i18n("Also remove all icon replacements")
            }
        }
    }

    function resetAll(launchers: bool, replacements: bool): void {
        for (const key of advancedPage.plasmoidConfiguration.keys()) {
            // Plasma's own, and the note that old settings were carried over.
            if (key === "expanding" || key === "length" || key === "backgroundsMigrated")
                continue;
            if ((key === "launchers" && !launchers) || (key === "iconReplacements" && !replacements))
                continue;
            const defaultName = "cfg_" + key + "Default";
            if (defaultName in advancedPage)
                advancedPage["cfg_" + key] = advancedPage[defaultName];
        }
        resetStatusLabel.text = Wrappers.i18n("Settings reset. After you click Apply, the previous settings can't be restored.");
    }

    function applyImport() {
        const payload = importDialog.payload;
        for (const key of Object.keys(payload.settings)) {
            if (key === "expanding" || key === "length" || key === "iconReplacements")
                continue;
            const propName = "cfg_" + key;
            if (propName in advancedPage && importDialog.isChecked(importDialog.keySections[key] || "ConfigAdvanced"))
                advancedPage[propName] = payload.settings[key];
        }
        if (!importDialog.isChecked("iconReplacements")) {
            advancedPage.showConfigIoStatus(Wrappers.i18n("Settings imported. Click Apply to save them."), false);
            return;
        }
        const add = iconImportOptions.addToCurrent;
        DesktopActionsManager.importIcons(importDialog.path, iconImportOptions.themeMode, text => {
            let map;
            try {
                map = JSON.parse(text);
            } catch (e) {
                advancedPage.showConfigIoStatus(Wrappers.i18n("Failed to import the icon replacements."), true);
                return;
            }
            let current = {};
            try {
                current = JSON.parse(advancedPage.cfg_iconReplacements || "{}");
            } catch (e) {
                current = {};
            }
            const merged = add ? Object.assign(current, map) : map;
            advancedPage.cfg_iconReplacements = Object.keys(merged).length > 0 ? JSON.stringify(merged) : "";
            advancedPage.showConfigIoStatus(Wrappers.i18n("Settings imported. Click Apply to save them."), false);
        });
    }
}
