/* eslint-disable */
// @ts-nocheck
/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2023-2024 Fushan Wen <qydwhotmail@gmail.com>
    SPDX-FileCopyrightText: 2024 ivan tkachenko <me@ratijas.tk>
    SPDX-FileCopyrightText: 2020-2023 Nate Graham <nate@kde.org>
    SPDX-FileCopyrightText: 2022-2023 Alexandra <alexankitty@gmail.com>
    SPDX-FileCopyrightText: 2023 Marco Martin <notmart@gmail.com>
    SPDX-FileCopyrightText: 2012-2016 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library
.import org.kde.taskmanager as TaskManager
.import org.kde.plasma.core as PlasmaCore // Needed by TaskManager

// Can't be `let`, or else QML counterpart won't be able to assign to it.
var taskManagerInstanceCount = 0;

// Which instance launched an app, so the per-screen instances can tell whose
// startup feedback it is: startup tasks carry no screen, so the screen filter
// lets them through on every panel. This library is shared by all instances
// in the shell, which is what makes the registry visible to each of them.
var launchClaims = {};
const LAUNCH_CLAIM_TTL_MS = 60000;

function launchClaimKeys(url, appId) {
    const keys = [];
    const urlStr = url ? String(url) : "";
    const normalizeId = id => String(id).toLowerCase().replace(/\.desktop$/, "");
    if (urlStr) {
        keys.push("u:" + urlStr);
        const fileName = urlStr.replace(/^applications:/, "").split("/").pop();
        if (fileName.endsWith(".desktop")) {
            keys.push("a:" + normalizeId(fileName));
        }
    }
    if (appId) {
        keys.push("a:" + normalizeId(appId));
    }
    return keys;
}

function claimLaunch(tasksModel, index, instanceId) {
    if (!tasksModel || !index) {
        return;
    }
    const url = tasksModel.data(index, TaskManager.AbstractTasksModel.LauncherUrlWithoutIcon);
    const appId = tasksModel.data(index, TaskManager.AbstractTasksModel.AppId);
    const entry = { owner: instanceId, time: Date.now() };
    for (const key of launchClaimKeys(url, appId)) {
        launchClaims[key] = entry;
    }
}

// Returns the id of the instance that launched the app recently, or null.
function launchClaimOwner(url, appId) {
    const now = Date.now();
    for (const key of launchClaimKeys(url, appId)) {
        const entry = launchClaims[key];
        if (entry && now - entry.time < LAUNCH_CLAIM_TTL_MS) {
            return entry.owner;
        }
    }
    return null;
}

// Mouse wheel actions (wheelAction and friends in main.xml).
const WheelNone = 0;
const WheelCycleGroup = 3;
const WheelCycleGroupSkipMinimized = 4;
const WheelVolume = 5;
// Over a group button only: nothing, whatever the wheel does elsewhere.
const WheelGroupNone = 6;

function isGroupWheelAction(action) {
    return action === WheelCycleGroup || action === WheelCycleGroupSkipMinimized;
}

// The wheel action away from group buttons. A group-only action there is
// what wheelAction held before group buttons got their own setting: it
// never did anything away from them.
function wheelElsewhereAction(elsewhere) {
    return isGroupWheelAction(elsewhere) ? WheelNone : elsewhere;
}

// The wheel action over a group button, or 0 for "as elsewhere".
// -1 (never set) keeps the old behavior: a group-only wheelAction applied
// over groups.
function wheelGroupChoice(group, elsewhere) {
    if (group === -1)
        return isGroupWheelAction(elsewhere) ? elsewhere : WheelNone;
    return group;
}

// What the wheel does over a group button, never "as elsewhere": the
// settings name it. Volume elsewhere is the group's volume here.
function wheelGroupResolved(group, elsewhere) {
    const choice = wheelGroupChoice(group, elsewhere);
    if (choice !== WheelNone)
        return choice;
    const action = wheelElsewhereAction(elsewhere);
    return action === WheelNone ? WheelGroupNone : action;
}

// What the wheel does off the task buttons, as the settings name it. -1
// (never set) follows the task buttons; there the volume is the active
// window's.
function wheelEmptyResolved(empty, elsewhere) {
    return empty !== -1 ? empty : wheelElsewhereAction(elsewhere);
}

// The action to run for a wheel event, with or without Ctrl, over a group
// button, another task button or off the buttons.
function wheelActionFor(config, ctrl, overGroup, offButtons) {
    const elsewhere = ctrl ? config.wheelCtrlAction : config.wheelAction;
    if (offButtons)
        return wheelEmptyResolved(ctrl ? config.wheelCtrlEmptyAction : config.wheelEmptyAction, elsewhere);
    if (overGroup) {
        const group = wheelGroupChoice(ctrl ? config.wheelCtrlGroupAction : config.wheelGroupAction, elsewhere);
        if (group === WheelGroupNone)
            return WheelNone;
        if (group !== WheelNone)
            return group;
    }
    return wheelElsewhereAction(elsewhere);
}

function activateNextPrevTask(anchor, next, wheelSkipMinimized, tasks, groupOnly) {
    let taskIndexList = [];
    const activeTaskIndex = tasks.tasksModel.activeTask;

    const collectTasksFromGroup = (modelIndex) => {
        for (let j = 0; j < tasks.tasksModel.rowCount(modelIndex); ++j) {
            const childModelIndex = tasks.tasksModel.makeModelIndex(modelIndex.row, j);
            const childHidden = tasks.tasksModel.data(childModelIndex, TaskManager.AbstractTasksModel.IsHidden);
            if (!wheelSkipMinimized || !childHidden) {
                taskIndexList.push(childModelIndex);
            }
        }
    };

    if (groupOnly) {
        if (anchor && anchor.model && anchor.model.IsGroupParent) {
            collectTasksFromGroup(anchor.modelIndex());
        } else {
            return;
        }
    } else {
        // We subtract 1 from length because the last child is usually an invisible spacer or highlight item
        for (let i = 0; i < tasks.taskList.children.length - 1; ++i) {
            const task = tasks.taskList.children[i];
            if (!task.model || task.model.IsLauncher || task.model.IsStartup) {
                continue;
            }
            if (task.model.IsGroupParent) {
                collectTasksFromGroup(task.modelIndex());
            } else if (!wheelSkipMinimized || !task.model.IsHidden) {
                taskIndexList.push(task.modelIndex());
            }
        }
    }

    if (!taskIndexList.length) {
        return;
    }

    let target = taskIndexList[0];

    for (let i = 0; i < taskIndexList.length; ++i) {
        // Compare model indices. In QML/JS they might need special comparison or use a key
        if (tasks.tasksModel.data(taskIndexList[i], TaskManager.AbstractTasksModel.AppId) === tasks.tasksModel.data(activeTaskIndex, TaskManager.AbstractTasksModel.AppId) &&
            tasks.tasksModel.data(taskIndexList[i], TaskManager.AbstractTasksModel.WinIdList)[0] === tasks.tasksModel.data(activeTaskIndex, TaskManager.AbstractTasksModel.WinIdList)[0]) {
            
            if (next) {
                target = taskIndexList[(i + 1) % taskIndexList.length];
            } else {
                target = taskIndexList[(i - 1 + taskIndexList.length) % taskIndexList.length];
            }
            break;
        }
    }

    tasks.tasksModel.requestActivate(target);
}

function activateTask(index, model, modifiers, task, plasmoid, tasks, windowViewAvailable) {
    if (modifiers & Qt.ShiftModifier) {
        claimLaunch(tasks.tasksModel, index, plasmoid.id);
        tasks.tasksModel.requestNewInstance(index);
        return;
    }
    if (model.IsLauncher) {
        claimLaunch(tasks.tasksModel, index, plasmoid.id);
    }
    // Publish delegate geometry again if there are more than one task manager instance
    if (taskManagerInstanceCount >= 2) {
        tasks.tasksModel.requestPublishDelegateGeometry(task.modelIndex(), task.getGlobalRect(), task);
    }

    if (model.IsGroupParent) {
        // Option 1 (default): Cycle through this group's tasks
        // ====================================================
        // If the grouped task does not include the currently active task, bring
        // forward the most recently used task in the group according to the
        // Stacking order.
        // Otherwise cycle through all tasks in the group without paying attention
        // to the stacking order, which otherwise would change with every click
        if (plasmoid.configuration.groupedTaskVisualization === 0) {
            let childTaskList = [];
            let highestStacking = -1;
            let lastUsedTask = undefined;

            // Build list of child tasks and get stacking order data for them
            for (let i = 0; i < tasks.tasksModel.rowCount(index); ++i) {
                const childTaskModelIndex = tasks.tasksModel.makeModelIndex(index.row, i);
                childTaskList.push(childTaskModelIndex);
                const stacking = tasks.tasksModel.data(childTaskModelIndex, TaskManager.AbstractTasksModel.StackingOrder);
                if (stacking > highestStacking) {
                    highestStacking = stacking;
                    lastUsedTask = childTaskModelIndex;
                }
            }

            // If the active task is from a different app from the group that
            // was clicked on switch to the last-used task from that app.
            if (!childTaskList.some(index => tasks.tasksModel.data(index, TaskManager.AbstractTasksModel.IsActive))) {
                tasks.tasksModel.requestActivate(lastUsedTask);
            } else {
                // If the active task is already among in the group that was
                // activated, cycle through all tasks according to the order of
                // the immutable model index so the order doesn't change with
                // every click.
                for (let j = 0; j < childTaskList.length; ++j) {
                    const childTask = childTaskList[j];
                    if (tasks.tasksModel.data(childTask, TaskManager.AbstractTasksModel.IsActive)) {
                        // Found the current task. Activate the next one
                        let nextTask = j + 1;
                        if (nextTask >= childTaskList.length) {
                            nextTask = 0;
                        }
                        tasks.tasksModel.requestActivate(childTaskList[nextTask]);
                        break;
                    }
                }
            }
        }

        // Option 2: show tooltips for all child tasks
        // ===========================================
        else if (plasmoid.configuration.groupedTaskVisualization === 1) {
            if (tasks.toolTipOpenedByClick) {
                tasks.toolTipOpenedByClick.closeTooltip();
            } else {
                task.openTooltip(true);
            }
        }

        // Option 3: show Window View for all child tasks
        // ==============================================
        // Only when the Window View effect is enabled; if not, fall through
        // to the next option.
        else if (plasmoid.configuration.groupedTaskVisualization === 2 && windowViewAvailable) {
            task.closeTooltip();
            tasks.activateWindowView(model.WinIdList);
        }

        // Option 4: show a textual list
        // =============================
        // The stock task manager opens a GroupDialog here; this one opens the
        // group tooltip, as option 2 does. Also the fallback when Window View
        // is chosen but not available.
        else {
            if (tasks.toolTipOpenedByClick) {
                tasks.toolTipOpenedByClick.closeTooltip();
            } else {
                task.openTooltip(true);
            }
        }
    } else {
        if (model.IsMinimized) {
            tasks.tasksModel.requestToggleMinimized(index);
            tasks.tasksModel.requestActivate(index);
        } else if (model.IsActive && plasmoid.configuration.minimizeActiveTaskOnClick) {
            tasks.tasksModel.requestToggleMinimized(index);
        } else {
            tasks.tasksModel.requestActivate(index);
        }
    }
}

function taskPrefix(prefix, location) {
    let effectivePrefix;

    switch (location) {
        case PlasmaCore.Types.LeftEdge:
            effectivePrefix = "west-" + prefix;
            break;
        case PlasmaCore.Types.TopEdge:
            effectivePrefix = "north-" + prefix;
            break;
        case PlasmaCore.Types.RightEdge:
            effectivePrefix = "east-" + prefix;
            break;
        default:
            effectivePrefix = "south-" + prefix;
    }
    return [effectivePrefix, prefix];
}

function taskPrefixHovered(prefix, location, config) {
    return [
        ...taskPrefix((prefix || "launcher") + "-hover", location, config),
        ...prefix ? taskPrefix("hover", location, config) : [],
        ...taskPrefix(prefix, location, config),
    ];
}

/**
 * Resolve the base indicator color based on configuration flags.
 * Shared between production Indicators.qml and config LivePreview.qml.
 *
 * @param {bool} useAccent - indicatorAccentColor config flag
 * @param {bool} useDominant - indicatorDominantColor config flag
 * @param {color} accentColor - Kirigami.Theme.highlightColor (or equivalent)
 * @param {color} dominantColor - tinted icon dominant color
 * @param {color} customColor - indicatorCustomColor config value
 * @returns {color} The resolved base color
 */
function resolveIndicatorBaseColor(useAccent, useDominant, accentColor, dominantColor, customColor) {
    if (useAccent) {
        return accentColor;
    } else if (useDominant) {
        return dominantColor;
    }
    return customColor;
}

/**
 * Calculate the average color based on the Kirigami ImageColors palette swatches weighted by their ratios.
 * Falls back to the raw image average if palette is empty or ratios are zero.
 *
 * @param {list} palette - The palette array from Kirigami.ImageColors
 * @param {color} fallbackAvg - The average property from Kirigami.ImageColors
 * @returns {color} The calculated palette-weighted average color
 */
function getAveragePaletteColor(palette, fallbackAvg) {
    if (!palette || palette.length === 0) {
        return fallbackAvg;
    }
    
    let totalRatio = 0;
    let r = 0, g = 0, b = 0;
    
    for (let i = 0; i < palette.length; ++i) {
        let swatch = palette[i];
        let c = Qt.color(swatch.color);
        let ratio = swatch.ratio;
        
        r += c.r * ratio;
        g += c.g * ratio;
        b += c.b * ratio;
        totalRatio += ratio;
    }
    
    if (totalRatio === 0) {
        return fallbackAvg;
    }
    
    return Qt.rgba(r / totalRatio, g / totalRatio, b / totalRatio, 1.0);
}

/**
 * Harmonize a raw icon color (whether average or dominant) with the theme background.
 * Adjusts saturation and limits lightness to fit perfectly in dark/light panels.
 *
 * @param {color} iconColor - The color to harmonize (e.g. average or dominant)
 * @param {color} dominantColor - The dominant color from Kirigami.ImageColors
 * @param {color} themeBgColor - Kirigami.Theme.backgroundColor
 * @param {bool} isAverageMode - True if using the average color mode
 * @returns {color} The harmonized color
 */
function harmonizeIconColor(iconColor, dominantColor, themeBgColor, isAverageMode) {
    let c = Qt.color(iconColor);
    let dom = Qt.color(dominantColor);
    let bg = Qt.color(themeBgColor);
    
    // Check if the current theme is dark
    let isDark = (bg.r + bg.g + bg.b) / 3 < 0.5;
    
    let targetHue = c.hslHue;
    let targetSat = c.hslSaturation;
    let targetLight = c.hslLightness;
    
    let blendHue = dom.hslHue >= 0 ? dom.hslHue : targetHue;
    let blendSat = dom.hslSaturation >= 0 ? dom.hslSaturation : targetSat;
    
    if (isAverageMode) {
        // Average mode can yield muddy/desaturated mixtures due to linear RGB mixing.
        // We restore pure hue definition by using the dominant hue, which is highly clean.
        if (blendHue >= 0) {
            targetHue = blendHue;
            targetSat = Math.max(targetSat, blendSat * 0.8);
        }
    }
    
    // Cap/adjust lightness based on whether the theme is dark or light
    if (isDark) {
        // Dark theme: cap lightness so the card stays a dark tint.
        // Warm colors (red, orange, yellow, magenta/pink) need a slightly higher lightness
        // limit (up to 30%) to prevent them from becoming an ugly muddy brown/olive.
        let maxLight = 0.22;
        let hueDegrees = targetHue * 360;
        if (hueDegrees >= 0 && (hueDegrees < 75 || hueDegrees > 315)) {
            maxLight = 0.30;
        }
        
        if (targetLight > maxLight) {
            targetLight = maxLight;
        } else if (targetLight < 0.12) {
            targetLight = 0.12;
        }
    } else {
        // Light theme: boost lightness to 88% - 95% and limit saturation for soft, clean pastel tints
        if (targetLight < 0.88) {
            targetLight = 0.88;
        } else if (targetLight > 0.95) {
            targetLight = 0.95;
        }
        if (targetSat > 0.30) {
            targetSat = 0.30;
        }
    }
    
    return Qt.hsla(targetHue, targetSat, targetLight, 1.0);
}

// Icon replacements (Task Styling > Icon Replacements): a custom icon for an
// app, kept in the widget's settings as JSON, {key: icon}. The key is the
// app's .desktop id ("applications:org.kde.dolphin.desktop") when the task
// has one, KWin's "desktop file" window rule included, else the window's
// app id or WM_CLASS ("wmclass:foo"). The icon is an icon name or a file URL.
function parseIconReplacements(json) {
    if (!json)
        return {};
    try {
        const map = JSON.parse(json);
        return map && typeof map === "object" && !Array.isArray(map) ? map : {};
    } catch (e) {
        return {};
    }
}

function iconReplacementKey(model) {
    if (!model)
        return "";
    const url = model.LauncherUrlWithoutIcon ? String(model.LauncherUrlWithoutIcon) : "";
    if (url.startsWith("applications:"))
        return url;
    if (url.startsWith("file://") && url.endsWith(".desktop"))
        return "applications:" + url.substring(url.lastIndexOf("/") + 1);
    const appId = model.AppId ? String(model.AppId) : "";
    return appId ? "wmclass:" + appId : "";
}


// Letter Jump: a key for every task button by its place, the home row
// first, as in Vimium; a pinned app keeps its place, so its letter too.
// Keys are matched by their place on the keyboard (XKB keycodes, evdev + 8),
// so the hints work in any layout. Returns [{ label, code }] for `count`
// buttons; buttons past the last key get none.
const hintKeys = [
    ["A", 38], ["S", 39], ["D", 40], ["F", 41], ["J", 44], ["K", 45], ["L", 46], ["G", 42], ["H", 43],
    ["Q", 24], ["W", 25], ["E", 26], ["R", 27], ["T", 28], ["Y", 29], ["U", 30], ["I", 31], ["O", 32], ["P", 33],
    ["Z", 52], ["X", 53], ["C", 54], ["V", 55], ["B", 56], ["N", 57], ["M", 58],
    ["1", 10], ["2", 11], ["3", 12], ["4", 13], ["5", 14], ["6", 15], ["7", 16], ["8", 17], ["9", 18], ["0", 19]
];

function assignHintKeys(count) {
    const result = [];
    for (let i = 0; i < count; ++i)
        result.push(i < hintKeys.length ? { label: hintKeys[i][0], code: hintKeys[i][1] } : { label: "", code: -1 });
    return result;
}

// The background schemes (the Background panel under Task Styling › Task
// Button). A scheme gives each state's background: 0 none, 1 the Plasma
// style's, 2 the icon's dominant color, 3 a custom color. The scheme shown
// is the one the states match, "custom" when none.
const taskStateKeys = ["backgroundActive", "backgroundInactive", "backgroundMinimized", "backgroundHovered", "backgroundAttention"];

function taskStatesPreset(index) {
    switch (index) {
    case 0: // Standard: the theme's look for every state, as Plasma's task manager.
        return { backgroundActive: 1, backgroundInactive: 1, backgroundMinimized: 1, backgroundHovered: 1, backgroundAttention: 1 };
    case 1: // Adaptive: every window in its icon's color.
        return { backgroundActive: 2, backgroundInactive: 2, backgroundMinimized: 2, backgroundHovered: 2, backgroundAttention: 1 };
    case 2: // Accent: only where it tells something: the active window, the
            // hovered button (feedback), a window demanding attention.
        return { backgroundActive: 1, backgroundInactive: 0, backgroundMinimized: 0, backgroundHovered: 1, backgroundAttention: 1 };
    case 3: // Minimal: only the feedback: the hovered button and attention.
        return { backgroundActive: 0, backgroundInactive: 0, backgroundMinimized: 0, backgroundHovered: 1, backgroundAttention: 1 };
    }
    return null;
}

// The scheme the given values make, or 4 (custom).
function matchTaskStatesPreset(values) {
    for (let i = 0; i < 4; ++i) {
        const preset = taskStatesPreset(i);
        if (taskStateKeys.every(key => preset[key] === values[key]))
            return i;
    }
    return 4;
}

// The per-state settings from the old background ones (Button background:
// all / active and hovered / none; Colorize, its color, Colorize inactive;
// the attention color), written once.
function migrateTaskStates(config) {
    if (config.backgroundsMigrated)
        return;
    const none = !!config.disableButtonSvg;
    const inactiveToo = !none && !config.disableButtonInactiveSvg;
    const colored = config.buttonColorize ? (config.buttonColorizeDominant ? 2 : 3) : 1;
    const inactive = inactiveToo ? (config.buttonColorize && config.buttonColorizeInactive ? colored : 1) : 0;
    const values = {
        backgroundActive: none ? 0 : colored,
        backgroundInactive: inactive,
        backgroundMinimized: inactive,
        backgroundHovered: none ? 0 : colored,
        backgroundAttention: none ? 0 : (config.attentionCustomColorEnabled ? 3 : 1)
    };
    for (const key of taskStateKeys)
        config[key] = values[key];
    for (const key of ["backgroundActiveColor", "backgroundInactiveColor", "backgroundMinimizedColor", "backgroundHoveredColor"])
        config[key] = config.buttonColorizeCustom;
    config.backgroundAttentionColor = config.attentionCustomColor;
    config.backgroundsMigrated = true;
}

// Window indicators: one per window, in the group's window order. Which
// windows get one, and where the "+" goes, for n windows, `main` the one the
// others are placed around (the active one), at most m indicators. With more
// windows than m: around `main`, the side nearer the group's edge gets fewer,
// and with `plus` a "+" stands in for the outermost one on the side with more
// hidden windows. Returns [{ win, plus }] in order.
function indicatorMarks(n, main, m, plus) {
    m = Math.max(1, m);
    main = Math.max(0, Math.min(n - 1, main));
    if (n <= m)
        return Array.from({ length: n }, (_, i) => ({ win: i, plus: false }));
    const others = m - 1;
    let left, right;
    if (main === 0) {
        left = 0;
        right = others;
    } else if (main === n - 1) {
        left = others;
        right = 0;
    } else {
        const nearLeft = main <= n - 1 - main;
        const small = Math.max(Math.min(1, others), Math.floor(others / 2));
        const big = others - small;
        left = Math.min(nearLeft ? small : big, main);
        right = Math.min(nearLeft ? big : small, n - 1 - main);
        while (left + right < others) {
            if (main - left > 0)
                left++;
            else
                right++;
        }
    }
    const marks = [];
    for (let i = main - left; i <= main + right; i++)
        marks.push({ win: i, plus: false });
    const hiddenLeft = main - left;
    const hiddenRight = n - 1 - (main + right);
    if (plus && hiddenLeft + hiddenRight > 0) {
        const last = marks[marks.length - 1];
        const first = marks[0];
        if (hiddenRight >= hiddenLeft && last.win !== main)
            last.plus = true;
        else if (first.win !== main)
            first.plus = true;
        else if (last.win !== main)
            last.plus = true;
    }
    return marks;
}

// Indicator presets: the settings each sets; any other value of them makes
// the look "Custom". 0 Line (the active window's indicator fills the button,
// the others dots), 1 Dashes, 2 Dots. Line and Dashes don't size the active
// one apart, so the group and hover sizes don't apply to them either.
const indicatorPresetKeys = ["indicatorActiveFill", "indicatorSize", "indicatorLength", "indicatorRadius", "indicatorResize", "indicatorActiveSize", "indicatorActiveLength", "indicatorHoverSeparate", "indicatorGroupSeparate"];

function indicatorPreset(index) {
    switch (index) {
    case 0:
        return { indicatorActiveFill: true, indicatorSize: 3, indicatorLength: 3, indicatorRadius: 100, indicatorResize: false };
    case 1:
        return { indicatorActiveFill: false, indicatorSize: 4, indicatorLength: 8, indicatorRadius: 100, indicatorResize: false };
    case 2:
        // The active window's dot a little bigger; its own sizes for a group
        // and under the cursor off, or they'd make it a dash.
        return { indicatorActiveFill: false, indicatorSize: 5, indicatorLength: 5, indicatorRadius: 100, indicatorResize: true, indicatorActiveSize: 6, indicatorActiveLength: 6, indicatorHoverSeparate: false, indicatorGroupSeparate: false };
    }
    return null;
}

// The preset the given values make, or 3 (custom). A preset only checks the
// keys it sets: Line has no active size of its own.
function matchIndicatorPreset(values) {
    for (let i = 0; i < 3; ++i) {
        const preset = indicatorPreset(i);
        if (Object.keys(preset).every(key => preset[key] === values[key]))
            return i;
    }
    return 3;
}

// The old style (0 Line, 1 Dashes) to the one indicator type: a line is the
// active window's indicator filling the button. The sizes stay the user's.
function migrateIndicators(config) {
    if (config.indicatorsMigrated)
        return;
    config.indicatorActiveFill = config.indicatorStyle === 0;
    config.indicatorsMigrated = true;
}
