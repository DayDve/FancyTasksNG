/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2025 SushiTrash <strash137@gmail.com>
    SPDX-FileCopyrightText: 2024 ivan tkachenko <me@ratijas.tk>
    SPDX-FileCopyrightText: 2022-2023 Alexandra <alexankitty@gmail.com>
    SPDX-FileCopyrightText: 2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.plasma.configuration

ConfigModel {
    // qmllint disable unqualified
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Quick Setup")
        icon: Qt.resolvedUrl("../icons/settings/quick-setup.svg")
        source: "../config/ConfigQuickSetup.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Task Layout")
        icon: Qt.resolvedUrl("../icons/settings/task-layout.svg")
        source: "../config/ConfigLayout.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Task Styling")
        icon: Qt.resolvedUrl("../icons/settings/task-styling.svg")
        source: "../config/ConfigTaskStyle.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Window Indicators")
        icon: Qt.resolvedUrl("../icons/settings/window-indicators.svg")
        source: "../config/ConfigWindowIndicators.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "App Signals")
        icon: Qt.resolvedUrl("../icons/settings/app-signals.svg")
        source: "../config/ConfigAppSignals.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Task Actions")
        icon: Qt.resolvedUrl("../icons/settings/task-actions.svg")
        source: "../config/ConfigTaskActions.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Task Tooltips")
        icon: Qt.resolvedUrl("../icons/settings/task-tooltips.svg")
        source: "../config/ConfigTooltips.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Context Menu")
        icon: Qt.resolvedUrl("../icons/settings/context-menu.svg")
        source: "../config/ConfigContextMenu.qml"
    }
    ConfigCategory {
        name: i18nc("Short section name in the settings sidebar", "Pinned Applications")
        icon: Qt.resolvedUrl("../icons/settings/pinned-applications.svg")
        source: "../config/ConfigPinnedApps.qml"
    }
    ConfigCategory {
        name: i18n("Advanced")
        icon: Qt.resolvedUrl("../icons/settings/advanced.svg")
        source: "../config/ConfigAdvanced.qml"
    }
}
