/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library

// Mock tasks for the settings previews (PreviewPanel), with TasksModel role
// names; the mock* roles stand for what the delegates otherwise get from
// the app (notification count, progress, audio).

function mockTask(icon, name, extra) {
    return Object.assign({
        decoration: icon, display: name, AppId: "",
        IsWindow: true, IsLauncher: false, IsStartup: false,
        IsActive: false, IsMinimized: false, IsDemandingAttention: false,
        IsGroupParent: false, ChildCount: 0,
        mockBadgeCount: 0, mockProgress: -1, mockPlaying: false, mockMuted: false
    }, extra);
}

// The tasks laid out for the grouping settings. Row 1 is the active Dolphin
// window (or group). compact leaves out the last ones, for small previews.
function tasks(groupMode, groupPopups, compact) {
    const list = [];
    const grouped = groupMode !== 0 && groupPopups;
    const sideBySide = groupMode !== 0 && !groupPopups;
    list.push(mockTask("plasmadiscover", "Discover", { IsMinimized: true, mockProgress: 0.7 }));
    list.push(mockTask("org.kde.dolphin", "Dolphin", grouped
        ? { IsActive: true, IsGroupParent: true, ChildCount: 2, mockBadgeCount: 3 }
        : { IsActive: true, mockBadgeCount: 3 }));
    if (sideBySide)
        list.push(mockTask("org.kde.dolphin", "Dolphin", {}));
    list.push(mockTask("utilities-terminal", "Konsole", { mockBadgeCount: 12 }));
    if (compact)
        return list;
    list.push(mockTask("internet-web-browser", "Browser", { mockPlaying: true }));
    if (groupMode === 0)
        list.push(mockTask("org.kde.dolphin", "Dolphin", {}));
    return list;
}

// Puts the tasks into model in place: a row that stays keeps its delegate
// (a whole new button for each of a page's previews is slow), only its
// roles change. Every mock task has the same roles, so set() leaves none
// behind.
function sync(model, list) {
    for (let i = 0; i < list.length; ++i) {
        if (i < model.count)
            model.set(i, list[i]);
        else
            model.append(list[i]);
    }
    while (model.count > list.length)
        model.remove(model.count - 1);
}

// Fills model with tasks laid out for the grouping settings.
function fill(model, groupMode, groupPopups, compact) {
    sync(model, tasks(groupMode, groupPopups, compact));
}
