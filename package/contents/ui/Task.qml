/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2022-2025 Luis Bocanegra <luisbocanegra17b@gmail.com>
    SPDX-FileCopyrightText: 2025 SushiTrash <namanrajhans@gmail.com>
    SPDX-FileCopyrightText: 2025 SushiTrash <strash137@gmail.com>
    SPDX-FileCopyrightText: 2023-2024 Fushan Wen <qydwhotmail@gmail.com>
    SPDX-FileCopyrightText: 2023-2024 Marco Martin <notmart@gmail.com>
    SPDX-FileCopyrightText: 2023-2024 Nate Graham <nate@nate.org>
    SPDX-FileCopyrightText: 2024 Bharadwaj Raju <bharadwaj.raju777@protonmail.com>
    SPDX-FileCopyrightText: 2024 Niccolò Venerandi <niccolo@venerandi.com>
    SPDX-FileCopyrightText: 2024 Yifan Zhu <fanzhuyifan@gmail.com>
    SPDX-FileCopyrightText: 2024 ivan tkachenko <me@ratijas.tk>
    SPDX-FileCopyrightText: 2022-2023 Alexandra <alexankitty@gmail.com>
    SPDX-FileCopyrightText: 2023 Andrei Shevchuk <andrei@shevchuk.co>
    SPDX-FileCopyrightText: 2023 Nicolas Fella <nicolas.fella@gmx.de>
    SPDX-FileCopyrightText: 2023 Noah Davis <noahadvs@gmail.com>
    SPDX-FileCopyrightText: 2012-2013 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.ksvg as KSvg
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import QtQuick.Effects

import "code/layoutmetrics.js" as LayoutMetrics
import "code/tools.js" as TaskTools
import "code/singletones"

Item {
    id: task
    readonly property alias frame: backgroundFrame
    z: highlighted ? 10 : (badgeVisible || playingAudio || muted) ? 1 : 0

    // Cached properties for optimization
    readonly property var config: task.tasksRoot.config
    // The edge buttons face, which a floating widget can override.
    readonly property int location: task.tasksRoot ? task.tasksRoot.effectiveLocation : Plasmoid.location

    // False for a task that is only shown, as in the settings preview: it
    // then takes no input and no keyboard focus.
    property bool interactive: true
    activeFocusOnTab: interactive
    opacity: tasksRoot.dragSource === task ? 0.5 : 1.0
    Behavior on opacity {
        NumberAnimation { duration: Kirigami.Units.shortDuration }
    }

    readonly property int _cfgIconSize: task.config.iconSizeOverride ? task.config.iconSizePx : (Math.min(tasksRoot.width, tasksRoot.height) * task.config.iconScale / 100)
    readonly property int _cfgZoom: (tasksRoot.iconsOnly && task.config.taskHoverEffect) ? task.config.iconZoomFactor : 0
    readonly property int _maxIconSize: _cfgIconSize + _cfgZoom
    property alias taskIcon: taskIconBox.icon
    readonly property bool iconOverflows: tasksRoot.vertical ? 
        (taskIcon.width > tasksRoot.width) : (taskIcon.height > tasksRoot.height)

    // What the tooltip is placed against. Its far side (away from the panel
    // edge) is the button's, or the zoomed icon's when that sticks out
    // further, pulled in so the tooltip, which keeps a transparent band on
    // that side for its shadow, ends up tooltipDistance away from it.
    Item {
        id: tooltipAnchor
        readonly property real reach: Math.max(0, taskIconBox.zoomedOverflow)
            + task.tasksRoot.tooltipDistance - task.tasksRoot.tooltipShadowBand
        readonly property int edge: task.location
        x: edge === PlasmaCore.Types.RightEdge ? -reach : 0
        y: (edge === PlasmaCore.Types.TopEdge || edge === PlasmaCore.Types.LeftEdge || edge === PlasmaCore.Types.RightEdge) ? 0 : -reach
        width: task.tasksRoot.vertical ? parent.width + reach : parent.width
        height: task.tasksRoot.vertical ? parent.height : parent.height + reach
        visible: false
    }
    property alias tooltipAnchor: tooltipAnchor
    property string tintColor: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark ?
        "#ffffff" : "#000000"

    rotation: (tasksRoot && task.config.reverseMode && tasksRoot.vertical) ?
        180 : 0

    // Rows on a horizontal panel, columns on a vertical one: the ones the
    // task list actually uses, which can be fewer than "at most" allows.
    readonly property int stripes: {
        const list = tasksRoot?.taskList;
        const count = list ? (tasksRoot.vertical ? list.columns : list.rows) : 0;
        return count > 0 ? count : (task.config.maxStripes || 1);
    }

    implicitHeight: {
        if (!tasksRoot) return 0;
        if (tasksRoot.vertical) {
            if (task.isIcon) {
                return (tasksRoot.width / task.stripes) + LayoutMetrics.verticalMargins(task.tasksRoot);
            }
            return LayoutMetrics.preferredMaxHeight(task.tasksRoot);
        } else {
            if (task.isIcon) {
                return (tasksRoot.height / task.stripes) + LayoutMetrics.verticalMargins(task.tasksRoot);
            }
            return Math.max(tasksRoot.height / task.stripes, LayoutMetrics.preferredMinHeight(task.tasksRoot));
        }
    }
    implicitWidth: {
        if (!tasksRoot) return 0;
        if (tasksRoot.vertical) {
            if (task.isIcon) {
                return (tasksRoot.width / task.stripes) + LayoutMetrics.horizontalMargins(task.tasksRoot);
            }
            return Math.max(LayoutMetrics.preferredMinWidth(task.tasksRoot), Math.min(LayoutMetrics.preferredMaxWidth(task.tasksRoot), tasksRoot.width / task.stripes));
        } else {
            if (task.isIcon) {
                return (tasksRoot.height / task.stripes) + LayoutMetrics.horizontalMargins(task.tasksRoot);
            }
            return task.classicButtonWidth;
        }
    }

    // Classic mode: a combined group's window count, at the button's right
    // edge after its title. The title is elided before it, the count isn't.
    readonly property bool showsWindowCount: !task.tasksRoot.iconsOnly && task.config.groupWindowCount
        && !!task.model && task.model.IsGroupParent && task.childCount > 1
    readonly property real windowCountWidth: task.showsWindowCount ? windowCount.implicitWidth + LayoutMetrics.labelMargin : 0

    // Every button gets the full max width, like the classic taskbar, unless
    // "fit to title" is on: then icon + title, kept within [min, max].
    readonly property real classicButtonWidth: {
        const maxWidth = LayoutMetrics.preferredMaxWidth(task.tasksRoot);
        // An elided title's widest line is shorter than the room it had, so
        // fitting to it would cut the title off before the max width.
        if (!task.config.fitButtonToText || titleMeasure.truncated)
            return maxWidth;
        const contentWidth = task.labelChromeWidth + Math.ceil(titleMeasure.contentWidth);
        return Math.min(maxWidth, Math.max(task.config.minFitButtonLength, contentWidth));
    }
    // The frame's right margin scales with iconSpacing and is 0 when that's
    // 0, which would leave the title touching the button's edge. A fitted
    // title gets the icon-to-title gap after it as well; otherwise the title
    // keeps at least that gap from the edge. Reserved in the label itself, not
    // just added to the width, so it survives the clamp to the max width.
    readonly property real trailingLabelGap: task.config.fitButtonToText ? LayoutMetrics.labelMargin
        : Math.max(0, LayoutMetrics.labelMargin - LayoutMetrics.rightMargin(task.tasksRoot))
    readonly property real labelChromeWidth: LayoutMetrics.leftMargin(task.tasksRoot) + taskIconBox.width + LayoutMetrics.labelMargin + LayoutMetrics.rightMargin(task.tasksRoot) + task.trailingLabelGap + task.windowCountWidth

    // The title font: the one chosen in the settings, or the system font.
    readonly property var labelFont: {
        const font = Kirigami.Theme.defaultFont;
        let custom = {};
        try {
            custom = JSON.parse(task.config.labelFont || "{}") || {};
        } catch (e) {
            // A hand-edited value that isn't JSON: keep the system font.
        }
        return {
            family: custom.family || font.family,
            pointSize: custom.pointSize > 0 ? custom.pointSize : font.pointSize,
            weight: custom.weight > 0 ? custom.weight : font.weight,
            italic: !!custom.italic
        };
    }

    // Lays the title out exactly like the label would at the max width
    // (same wrapping, line limit and height), so contentWidth is the widest
    // line after wrapping - a two-line title fits to its longer line, not to
    // its single-line length. Kept separate from the label, which only gets
    // its text once it's wide enough to be shown. Narrowing the label down
    // to that width doesn't change where the lines break.
    Text {
        id: titleMeasure
        visible: false
        width: Math.max(0, LayoutMetrics.preferredMaxWidth(task.tasksRoot) - task.labelChromeWidth)
        height: label.height
        // Measured bold, so a fitted button doesn't change width when its
        // window is activated.
        font.family: label.font.family
        font.pointSize: label.font.pointSize
        font.italic: label.font.italic
        font.bold: true
        text: task.config.fitButtonToText && task.model ? (task.model.display || "") : ""
        textFormat: Text.PlainText
        wrapMode: label.wrapMode
        maximumLineCount: label.maximumLineCount
        elide: Text.ElideRight
    }

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.maximumWidth: (!tasksRoot || tasksRoot.vertical) ?
        -1 : ((task.model?.IsLauncher && !tasksRoot.iconsOnly) ? (tasksRoot.height / task.stripes) + LayoutMetrics.horizontalMargins(task.tasksRoot) : (tasksRoot.iconsOnly ? LayoutMetrics.preferredMaxWidth(task.tasksRoot) : task.classicButtonWidth))
    Layout.maximumHeight: (!tasksRoot || !tasksRoot.vertical) ?
        -1 : ((task.model?.IsLauncher && !tasksRoot.iconsOnly) ? (tasksRoot.width / tasksRoot.taskList.columns) + LayoutMetrics.verticalMargins(task.tasksRoot) : LayoutMetrics.preferredMaxHeight(task.tasksRoot))

    required property var model
    required property int index
    property /*main.qml*/  var tasksRoot

    readonly property int pid: (task.model && task.model.AppPid) ? task.model.AppPid : 0
    readonly property string appName: (task.model && task.model.AppName) ? task.model.AppName : ""
    readonly property string appId: (task.model && task.model.AppId) ? task.model.AppId.replace(/\.desktop/, '') : ""
    readonly property bool isIcon: task.model ? (tasksRoot.iconsOnly || !!task.model.IsLauncher) : tasksRoot.iconsOnly
    readonly property bool toolTipOpen: tasksRoot.currentHoveredTask === task

    property bool isWindow: !!(task.model && task.model.IsWindow)
    readonly property bool isHovered: tasksRoot.mouseHandler.hoveredItem === task
    
    // Modern taskState property for internal and Indicators.qml usage
    readonly property string taskState: {
        if (!task.model) return "normal";

        switch (true) {
            case (task.model.IsLauncher && task.winIdList.length === 0):
                return "launcher";
            case task.model.IsDemandingAttention:
                return "attention";
            case task.model.IsActive:
                return "active";
            case task.model.IsMinimized:
                return "minimized";
            default:
                return "inactive";
        }
    }

    property int childCount: (task.model && task.model.ChildCount) ? task.model.ChildCount : 0
    property int previousChildCount: 0
    property var contextMenu: null
    // standalone notification counting (BadgeManager singleton)
    property int lastSeenCount: 0
    property bool hasUnseenNotifications: false
    onToolTipOpenChanged: {
        if (toolTipOpen) {
            task.hasUnseenNotifications = false;
        }
    }
    onModelChanged: {
        if (task.model && task.model.IsActive) {
            task.hasUnseenNotifications = false;
        }
    }
    
    Connections {
        target: task.model
        enabled: !!task.model
        ignoreUnknownSignals: true
        function onIsActiveChanged() {
            if (task.model.IsActive) {
                task.hasUnseenNotifications = false;
            }
        }
    }
    
    // Settable, like the media state below, so the settings preview can show
    // a task without a real app behind it.
    property int badgeCount: {
        if (!task.model) return 0;
        return (BadgeManager.countVersion >= 0) ? BadgeManager.getUnreadCount(task.model.AppId, task.model.AppPid) : 0;
    }
    
    property real taskProgress: {
        if (!task.model) return -1.0;
        return (BadgeManager.countVersion >= 0) ? BadgeManager.getProgress(task.model.AppId, task.model.AppPid) : -1.0;
    }
    readonly property bool badgeVisible: {
        if (badgeCount <= 0) return false;
        if (!task.config.showBadgesOnLaunchers && task.winIdList.length === 0) {
            return false;
        }
        return true;
    }
    
    function adjustVolume(increment, isGlobal) {
        if (mediaController) {
            mediaController.adjustVolume(increment, isGlobal);
        }
    }

    function getGlobalRect(): /*QRect*/ var {
        if (!task) return Qt.rect(0, 0, 0, 0);
        const pos = task.mapToGlobal(0, 0);
        return Qt.rect(pos.x, pos.y, task.width, task.height);
    }


    Connections {
        target: task
        function onBadgeCountChanged() {
            if (task.badgeCount > task.lastSeenCount) {
                task.hasUnseenNotifications = true;
            } else if (task.badgeCount === 0) {
                task.hasUnseenNotifications = false;
            }
            task.lastSeenCount = task.badgeCount;
        }
    }


    property bool completed: false
    // The audio mark, the count and progress all hide with "Enable app signals" off.
    readonly property bool audioIndicatorsEnabled: task.config.showAppSignals && task.config.indicateAudioStreams
    readonly property bool countEnabled: task.config.showAppSignals && task.config.showBadges
    readonly property bool progressRingVisible: !!(task.model && task.model.IsWindow) && task.taskProgress >= 0
        && task.config.showAppSignals && task.config.indicatorProgressStyle === 7
    property var winIdList: {
        if (!task.model || !task.model.WinIdList) return [];
        // Deep copy without slice() just in case
        let list = [];
        let src = task.model.WinIdList;
        for (let i = 0; i < src.length; i++) {
            list.push(src[i]);
        }
        return list;
    }
    property bool wasMiddleClicked: false
    // When Force Quit was last chosen for this button (ms): its icon burns
    // if the button goes away soon after.
    property real forceQuitAt: 0

    // Media Controller Proxy Properties
    readonly property var mediaController: mediaControllerLoader.item
    property bool playingAudio: mediaController ? mediaController.playingAudio : false
    property bool muted: mediaController ? mediaController.muted : false
    property bool hasAudioStream: mediaController ? mediaController.hasAudioStream : false
    readonly property var audioStreams: mediaController ? mediaController.audioStreams : []
    readonly property var volumeOverlay: taskVolumeOverlayLoader.item

    readonly property bool highlighted: containsMouse || isHovered || (tasksRoot.currentHoveredTask === task) || 
        (task.contextMenu && task.contextMenu.status === PlasmaExtras.Menu.Open)


    // The cast is null while the loader's item isn't a TaskBadgeOverlay yet.
    readonly property bool isBadgeHovered: (badgeLoader.item as TaskBadgeOverlay)?.hovered ?? false
    readonly property bool containsMouse: task.interactive && (hoverHandler.hovered || isBadgeHovered)

    // Where the cursor was when a click hid the tooltip; null otherwise.
    property var reopenTooltipAt: null

    HoverHandler {
        enabled: task.interactive
        id: hoverHandler
        onPointChanged: {
            // A click hid the tooltip: it comes back once the cursor moves
            // on over the button, as on Windows, not while it stays put.
            if (hovered && task.reopenTooltipAt !== null) {
                const at = task.reopenTooltipAt;
                if (Math.abs(point.position.x - at.x) + Math.abs(point.position.y - at.y) > 3) {
                    task.reopenTooltipAt = null;
                    if (task.tasksRoot.currentHoveredTask !== task)
                        openTimer.restart();
                }
            }
            if (hovered && task.tasksRoot.instantHoveredTask === task) {
                let fraction;
                if (task.tasksRoot.vertical) {
                    const rawFraction = point.position.y / task.height;
                    fraction = task.config.reverseMode ? (1.0 - rawFraction) : rawFraction;
                } else {
                    const rawFraction = point.position.x / task.width;
                    const mirrored = task.tasksRoot.shouldBeMirrored(task.config.reverseMode, Qt.locale().textDirection, task.tasksRoot.vertical);
                    fraction = mirrored ? (1.0 - rawFraction) : rawFraction;
                }
                task.tasksRoot.instantHoveredFraction = Math.max(0.0, Math.min(1.0, fraction));
            }
        }
    }

    Timer {
        id: openTimer
        interval: 500
        onTriggered: {
            if (task.containsMouse) {
                task.openTooltip();
            }
        }
    }

    Timer {
        id: switchTimer
        interval: 150 // Small delay to allow diagonal movement without aggressive tooltip switching
        onTriggered: {
            if (task.containsMouse) {
                task.openTooltip();
            }
        }
    }

    onContainsMouseChanged: {
        if (containsMouse) {
            tasksRoot.instantHoveredTask = task;
            task.forceActiveFocus(Qt.MouseFocusReason);
            
            // If tooltip is already visible (switching between tasks), delay slightly to allow diagonal movement
            if (tasksRoot.currentHoveredTask && tasksRoot.currentHoveredTask !== task) {
                switchTimer.restart();
            } else {
                openTimer.restart();
            }
        } else {
            if (tasksRoot.instantHoveredTask === task) {
                tasksRoot.instantHoveredTask = null;
            }
            task.reopenTooltipAt = null;
            openTimer.stop();
            switchTimer.stop();
        }
    }

    onXChanged: {
        if (!task.completed) {
            return;
        }
        if (oldX < 0) {
            oldX = x;
            oldXIndex = index;
            return;
        }
        // With fitted widths a button also moves whenever a title before it
        // changes length; sliding then would make it overlap that neighbor
        // mid-animation on every title update, so only slide on a reorder.
        const reordered = index !== oldXIndex;
        oldXIndex = index;
        if (!reordered && task.config.fitButtonToText && !task.tasksRoot.iconsOnly) {
            oldX = x;
            return;
        }
        moveAnim.x = oldX - x + translateTransform.x;
        moveAnim.y = translateTransform.y;
        oldX = x;
        moveAnim.restart();
    }
    onYChanged: {
        if (!task.completed) {
            return;
        }
        if (oldY < 0) {
            oldY = y;
            return;
        }
        moveAnim.y = oldY - y + translateTransform.y;
        moveAnim.x = translateTransform.x;
        oldY = y;
        moveAnim.restart();
    }

    property real oldX: -1
    property int oldXIndex: -1
    property real oldY: -1
    SequentialAnimation {
        id: moveAnim
        property real x
        property real y
        onRunningChanged: {
            if (running) {
                ++task.tasksRoot.taskList.animationsRunning;
            } else {
                --task.tasksRoot.taskList.animationsRunning;
            }
        }
        ScriptAction {
            script: {
                translateTransform.x = moveAnim.x;
                translateTransform.y = moveAnim.y;
            }
        }
        PauseAnimation {
            // Neighbors wait for a close effect to play out in their way.
            duration: Math.max((task.tasksRoot.iconsOnly && task.config.closeAnimation > 0) ? 250 : 0, task.tasksRoot.moveHold)
        }
        ParallelAnimation {
            NumberAnimation {
                target: translateTransform
                properties: "x"
                to: 0
                easing.type: Easing.OutQuad
                duration: Kirigami.Units.longDuration
            }
            NumberAnimation {
                target: translateTransform
                properties: "y"
                to: 0
                easing.type: Easing.OutQuad
                duration: Kirigami.Units.longDuration
            }
        }
    }
    transform: Translate {
        id: translateTransform
    }

    Accessible.name: task.model ? task.model.display : ""
    Accessible.description: {
        if (!task.model || !task.model.display) {
            return "";
        }

        if (task.model.IsLauncher) {
            return Wrappers.i18nc("@info:usagetip %1 application name", "Launch %1", task.model.display);
        }

        // Matches what a click does (tools.js activateTask): the group
        // tooltip opens on click even with hover tooltips off, and without
        // the window view effect the text list is shown instead.
        const badgeDescription = task.badgeVisible
            ? Wrappers.i18ncp("@info:tooltip", "There is %1 new message.", "There are %1 new messages.", task.badgeCount) : "";
        let action = Wrappers.i18n("Activate %1", task.model.display);

        if (task.model.IsGroupParent) {
            switch (task.config.groupedTaskVisualization) {
            case 0:
                break;
            case 1:
                action = Wrappers.i18nc("@info:usagetip %1 task name", "Show Task tooltip for %1", task.model.display);
                break;
            case 2:
                if (tasksRoot.effectWatcher.registered) {
                    action = Wrappers.i18nc("@info:usagetip %1 task name", "Show windows side by side for %1", task.model.display);
                    break;
                }
                // fallthrough
            default:
                action = Wrappers.i18nc("@info:usagetip %1 task name", "Open textual list of windows for %1", task.model.display);
            }
        }

        return badgeDescription ? `${action}; ${badgeDescription}` : action;
    }
    Accessible.role: Accessible.Button
    Accessible.onPressAction: {
        task.showPress();
        leftTapHandler.leftClick();
    }

    onHighlightedChanged: {
        tasksRoot.cancelHighlightWindows();
    }

    onChildCountChanged: {
        if (task.model && TaskTools.taskManagerInstanceCount < 2 && task.childCount > task.previousChildCount) {
            tasksRoot.tasksModel.requestPublishDelegateGeometry(task.modelIndex(), task.getGlobalRect(), task);
        }

        task.previousChildCount = task.childCount;
    }

    onIndexChanged: {
        if (tasksRoot.currentHoveredTask === task) {
             tasksRoot.currentHoveredTask = null;
        }

        if (!tasksRoot.vertical) {
            tasksRoot.requestLayout();
        }
    }


    Keys.onMenuPressed: event => {
        task.menuWithShift = (event.modifiers & Qt.ShiftModifier) !== 0 || task.tasksRoot.shiftHeld;
        contextMenuTimer.start();
    }
    Keys.onReturnPressed: event => {
        TaskTools.activateTask(task.modelIndex(), task.model, event.modifiers, task, Plasmoid, tasksRoot, tasksRoot.effectWatcher.registered);
    }
    Keys.onEnterPressed: event => Keys.returnPressed(event)
    Keys.onSpacePressed: event => Keys.returnPressed(event)
    Keys.onUpPressed: event => Keys.leftPressed(event)
    Keys.onDownPressed: event => Keys.rightPressed(event)
    Keys.onLeftPressed: event => {
        if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.ShiftModifier)) {
            task.moveBy(-1);
        } else {
            event.accepted = false;
        }
    }
    Keys.onRightPressed: event => {
        if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.ShiftModifier)) {
            task.moveBy(1);
        } else {
            event.accepted = false;
        }
    }

    // Delegate rows are rows of the shown, possibly filtered, model, while
    // TasksModel.move() takes rows of the unfiltered one.
    function moveBy(delta: int): void {
        const proxy = tasksRoot.filteredTasksModel;
        const from = proxy.mapToSource(proxy.index(task.index, 0));
        const target = task.index + delta;
        const to = proxy.mapToSource(proxy.index(target, 0));
        if (from.valid && to.valid) {
            tasksRoot.tasksModel.move(from.row, to.row);
            tasksRoot.focusTaskAt(target);
        }
    }

    function modelIndex(): /*QModelIndex*/ var {
        if (tasksRoot && tasksRoot.filteredTasksModel) {
            const proxyIdx = tasksRoot.filteredTasksModel.index(task.index, 0);
            if (proxyIdx.valid) {
                return tasksRoot.filteredTasksModel.mapToSource(proxyIdx);
            }
        }
        if (tasksRoot && tasksRoot.tasksModel && task.index >= 0) {
            return tasksRoot.tasksModel.makeModelIndex(task.index);
        }
        return undefined;
    }


    function openTooltip(byClick = false): void {
        if (!task.config.enableToolTips)
            return;
        if (task.config.hideLauncherToolTips && task.model?.IsLauncher)
            return;
        task.tasksRoot.showTooltip(task, byClick);
    }

    // For when something in the tooltip was acted on: see main.dismissTooltip().
    function closeTooltip(): void {
        task.tasksRoot.dismissTooltip();
    }

    // Shift was held when the menu was asked for: it offers Force Quit.
    property bool menuWithShift: false

    function showContextMenu(args: var): void {
        task.closeTooltip();
        contextMenu = tasksRoot.createContextMenu(task, task.modelIndex(), args);
        contextMenu.show();
    }

    function toggleMuted(): void {
        if (task.mediaController) {
            task.mediaController.toggleMuted();
        }
    }


    Indicators {
        id: indicator
        taskCount: task.childCount
        taskItem: task
        frameSvgItem: backgroundFrame
        tasksRoot: task.tasksRoot
        visible: {
            if (!task.config.indicatorsEnabled || !task.model) return false;
            // Indicators should only be visible for running tasks, not pure launchers
            if (task.taskState === "launcher") return false;
            return true;
        }
        flow: Flow.LeftToRight
        spacing: Kirigami.Units.smallSpacing
        clip: false
    }

    TapHandler {
        enabled: task.interactive
        id: menuTapHandler
        acceptedButtons: Qt.LeftButton
        acceptedDevices: PointerDevice.TouchScreen |
            PointerDevice.Stylus
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onLongPressed: {
            task.showContextMenu({ shiftItems: task.menuWithShift && task.config.menuShiftItems });
            task.menuWithShift = false;
        }
    }

    TapHandler {
        enabled: task.interactive
        acceptedButtons: Qt.RightButton
        acceptedDevices: PointerDevice.Mouse |
            PointerDevice.TouchPad | PointerDevice.Stylus
        gesturePolicy: TapHandler.WithinBounds // Release grab when menu appears
        onPressedChanged: {
            if (pressed) {
                task.menuWithShift = (point.modifiers & Qt.ShiftModifier) !== 0 || task.tasksRoot.shiftHeld;
                contextMenuTimer.start();
            }
        }
    }

    Timer {
        id: contextMenuTimer
        interval: 0
        onTriggered: menuTapHandler.longPressed()
    }

    // With "Click feedback", a click shows like an ordinary button's:
    // icons-only, the icon shrinks a little (TaskIconBox); on a classic
    // panel, the button darkens. It shows for a quick click too, held for at
    // least a moment, and for activation from the keyboard.
    readonly property bool pressShown: task.config.clickFeedback && (leftTapHandler.pressed || pressHold.running)
    property real pressAmount: pressShown ? 1 : 0
    // Down at once, as a pressed button; back up quickly.
    Behavior on pressAmount {
        NumberAnimation {
            duration: task.pressShown ? 0 : Kirigami.Units.shortDuration
            easing.type: Easing.OutQuad
        }
    }
    Timer {
        id: pressHold
        interval: 80
    }
    function showPress(): void {
        pressHold.restart();
    }

    TapHandler {
        enabled: task.interactive
        id: leftTapHandler
        acceptedButtons: Qt.LeftButton
        onTapped: leftClick()
        onPressedChanged: if (pressed) pressHold.restart()

        function leftClick(): void {
            const shiftClick = (point.modifiers & Qt.ShiftModifier) !== 0;
            const dismissPinned = !shiftClick && task.tasksRoot.tooltipPinned && task.tasksRoot.toolTipOpenedByClick === task;
            const opensPreview = !shiftClick && task.model.IsGroupParent && task.config.groupedTaskVisualization !== 0
                && (task.config.groupedTaskVisualization !== 2 || !task.tasksRoot.effectWatcher.registered);
            if (!task.config.keepClickTooltipsOpen || !opensPreview || task.tasksRoot.currentHoveredTask !== task) {
                task.tasksRoot.currentHoveredTask = null;
            }
            openTimer.stop();
            if (task.containsMouse)
                task.reopenTooltipAt = hoverHandler.point.position;
            if (dismissPinned) {
                task.tasksRoot.dismissTooltip();
                return;
            }
            TaskTools.activateTask(task.modelIndex(), task.model, point.modifiers, task, Plasmoid, task.tasksRoot, task.tasksRoot.effectWatcher.registered);
        }
    }

    TapHandler {
        enabled: task.interactive
        acceptedButtons: Qt.MiddleButton
        onTapped: {
            const tModel = task.tasksRoot.tasksModel;
            const mIndex = task.modelIndex();

            switch (task.config.middleClickAction) {
                case 1: // Close
                    task.wasMiddleClicked = true;
                    tModel.requestClose(mIndex);
                    break;
                case 2: // NewInstance
                    TaskTools.claimLaunch(tModel, mIndex, Plasmoid.id);
                    tModel.requestNewInstance(mIndex);
                    break;
                case 3: // ToggleMinimized
                    tModel.requestToggleMinimized(mIndex);
                    break;
                case 4: // ToggleGrouping
                    tModel.requestToggleGrouping(mIndex);
                    break;
                case 5: // BringToCurrentDesktop
                    tModel.requestVirtualDesktops(mIndex, [task.tasksRoot.virtualDesktopInfo.currentDesktop]);
                    break;
            }
            task.tasksRoot.cancelHighlightWindows();
        }
    }

    TapHandler {
        enabled: task.interactive
        acceptedButtons: Qt.BackButton
        onTapped: {
            const playerData = task.tasksRoot.mediaRegistry.playerFor(task.model.LauncherUrlWithoutIcon, task.model.AppPid);
            if (playerData) {
                playerData.Previous();
            }
            task.tasksRoot.cancelHighlightWindows();
        }
    }

    TapHandler {
        enabled: task.interactive
        acceptedButtons: Qt.ForwardButton
        onTapped: {
            const playerData = task.tasksRoot.mediaRegistry.playerFor(task.model.LauncherUrlWithoutIcon, task.model.AppPid);
            if (playerData) {
                playerData.Next();
            }
            task.tasksRoot.cancelHighlightWindows();
        }
    }

    // The icon the button shows: the app's own, or its replacement.
    readonly property string iconReplacement: task.model && task.tasksRoot.iconReplacementFor ? task.tasksRoot.iconReplacementFor(task.model) : ""
    readonly property var iconSource: task.iconReplacement !== "" ? task.iconReplacement : (task.model ? task.model.decoration : "")

    // What the icon's colors are read from (ImageColors): the app's own icon,
    // or a replacement drawn out of sight here. Not the replacement's name or
    // file URL: ImageColors loads a file in the background and crashes when
    // its source changes meanwhile (Kirigami 6.31), taking plasmashell down;
    // an item it takes a picture of, without loading anything.
    Item {
        width: 0
        height: 0
        clip: true
        Kirigami.Icon {
            id: replacementProbe
            width: Kirigami.Units.iconSizes.large
            height: width
            visible: task.iconReplacement !== ""
            source: task.iconReplacement
        }
    }
    readonly property Item iconColorsProbe: replacementProbe
    readonly property var iconColorsSource: task.iconReplacement !== "" ? replacementProbe : (task.model ? task.model.decoration : "")

    KSvg.FrameSvgItem {
        id: backgroundFrame

        Kirigami.ImageColors {
            id: imageColors
            source: task.iconColorsSource
            readonly property Connections probeChanges: Connections {
                target: task.iconColorsProbe
                function onValidChanged(): void { imageColors.update(); }
                function onSourceChanged(): void { imageColors.update(); }
            }
        }
        property color dominantColor: imageColors.dominant
        property color indicatorColor: Kirigami.ColorUtils.tintWithAlpha(dominantColor, task.tintColor, .38)

        readonly property int _vMargin: (!task.tasksRoot.vertical && task.tasksRoot.taskList.rows > 1) ? LayoutMetrics.iconMargin : 0
        readonly property int _hMargin: (task.tasksRoot.vertical && task.tasksRoot.taskList.columns > 1) ? LayoutMetrics.iconMargin : 0

        anchors {
            fill: parent
            topMargin: _vMargin
            bottomMargin: _vMargin
            leftMargin: _hMargin
            rightMargin: _hMargin
        }

        imagePath: "widgets/tasks"
        enabledBorders: task.config.useBorders ? 1 | 2 | 4 | 8 : 0
        // Hover effects are an icons-only feature; a classic panel always
        // shows the theme's hover state, as Plasma's own task manager does.
        property bool isHovered: task.highlighted && (!task.tasksRoot.iconsOnly || task.config.taskHoverEffect)
        
        property string basePrefix: !task.model ? "normal" :
                                    task.model.IsLauncher ? "" :
                                    task.model.IsDemandingAttention ? "attention" :
                                    task.model.IsMinimized ? "minimized" :
                                    task.model.IsActive ? "focus" : "normal"
        
        prefix: isHovered ?
            TaskTools.taskPrefixHovered(basePrefix, task.location) : TaskTools.taskPrefix(basePrefix, task.location)

        // This state's background (Task Button › Background): 0 none, 1 the
        // Plasma style's, 2 the icon's dominant color, 3 its own color.
        // Hovered goes first: it's the feedback on the button under the
        // cursor. A launcher has none but on hover (its prefix is empty).
        readonly property string stateKey: {
            if (!task.model)
                return "";
            if (backgroundFrame.isHovered)
                return "Hovered";
            if (task.model.IsLauncher)
                return "";
            if (task.model.IsDemandingAttention)
                return "Attention";
            if (task.model.IsActive)
                return "Active";
            return task.model.IsMinimized ? "Minimized" : "Inactive";
        }
        readonly property int backgroundMode: stateKey === "" ? 1 : task.config["background" + stateKey]
        // The border (Use Plasma borders) is not the background: with no
        // background it stays, around a see-through button.
        readonly property bool borderOnly: backgroundMode === 0 && task.config.useBorders
        visible: backgroundMode > 0 || borderOnly

        // Tinted: the theme's look of the state (its opacity) stays, so a
        // tinted inactive button is as faint as the theme draws one.
        function colorized(): bool {
            return backgroundFrame.backgroundMode >= 2;
        }
        layer.enabled: colorized() || borderOnly

        // A click on a classic panel: the button darkens for a moment.
        Rectangle {
            anchors.fill: parent
            visible: opacity > 0
            radius: Kirigami.Units.cornerRadius / 2
            // Black, not a theme color: a light one would brighten it in a
            // dark theme.
            color: "black"
            opacity: task.tasksRoot.iconsOnly ? 0 : 0.25 * task.pressAmount
        }

        layer.effect: MultiEffect {
            brightness: backgroundFrame.colorized() ? 1.0 : 0.0
            colorization: backgroundFrame.colorized() ? 1.0 : 0.0
            colorizationColor: backgroundFrame.backgroundMode === 2 ? backgroundFrame.indicatorColor
                : backgroundFrame.stateKey !== "" ? task.config["background" + backgroundFrame.stateKey + "Color"] : "transparent"
            // Border only: the theme's frame without its middle part.
            maskEnabled: backgroundFrame.borderOnly
            maskSource: borderMask
        }

        // The frame's border pieces, opaque; the middle left out.
        Item {
            id: borderMask
            anchors.fill: parent
            visible: false
            layer.enabled: backgroundFrame.borderOnly
            Rectangle {
                width: parent.width
                height: backgroundFrame.fixedMargins.top
            }
            Rectangle {
                y: parent.height - height
                width: parent.width
                height: backgroundFrame.fixedMargins.bottom
            }
            Rectangle {
                width: backgroundFrame.fixedMargins.left
                height: parent.height
            }
            Rectangle {
                x: parent.width - width
                width: backgroundFrame.fixedMargins.right
                height: parent.height
            }
        }

        // Avoid repositioning delegate item after dragFinished
        DragHandler {
            enabled: task.interactive
            id: dragHandler
            grabPermissions: PointerHandler.CanTakeOverFromHandlersOfDifferentType

            function setRequestedInhibitDnd(value: bool): void {
                // This is modifying the value in the panel containment that
                // inhibits accepting drag and drop, so that we don't accidentally
                // drop the task on this panel.
                let item = this;
                while (item.parent) {
                    item = item.parent;
                    if (item.appletRequestsInhibitDnD !== undefined) {
                        item.appletRequestsInhibitDnD = value;
                    }
                }
            }

            onActiveChanged: {
                if (active) {
                        const grabWidth = Math.floor(task.taskIcon.width);
                        const grabHeight = Math.floor(task.taskIcon.height);
                        if (!isFinite(grabWidth) || !isFinite(grabHeight) || grabWidth <= 0 || grabHeight <= 0) {
                            return;
                        }

                        task.taskIcon.grabToImage(result => {
                            if (!dragHandler || !dragHandler.active || !task || !task.tasksRoot || !task.tasksRoot.dragHelper) {
                                return;
                            }
                            setRequestedInhibitDnd(true);
                            task.tasksRoot.dragSource = task;
                            task.tasksRoot.dragHelper.Drag.imageSource = ""; // Reset to prevent engine warnings
                            task.tasksRoot.dragHelper.Drag.imageSource = result.url;
                            
                            let mime = {
                                "text/x-orgkdeplasmataskmanager_taskurl": (task.model.LauncherUrlWithoutIcon || "").toString(),
                                "application/x-orgkdeplasmataskmanager_taskbuttonitem": task.model.MimeData || "true",
                            };
                            // Without the file URL a launcher being dragged off to be
                            // unpinned can't be dropped as a .desktop file elsewhere.
                            const unpinnable = task.config.unpinByDrag && task.model.IsLauncher && task.winIdList.length === 0;
                            if (!unpinnable && task.model.MimeType && task.model.MimeData) {
                                mime[task.model.MimeType] = task.model.MimeData;
                            }
                            task.tasksRoot.dragHelper.Drag.mimeData = mime;

                            task.tasksRoot.dragHelper.Drag.active = dragHandler.active;
                        }, Qt.size(grabWidth, grabHeight));
                } else {
                    setRequestedInhibitDnd(false);
                    task.tasksRoot.dragHelper.Drag.active = false;
                    task.tasksRoot.dragHelper.Drag.imageSource = "";
                }
            }
        }
    }

    Loader {
        id: taskProgressOverlayLoader

        anchors.fill: backgroundFrame
        asynchronous: true
        // The ring style (7) is drawn by the badge overlay, around the count.
        active: !!(task.model && task.model.IsWindow) && task.taskProgress >= 0 && task.config.showAppSignals && task.config.indicatorProgressStyle > 0 && task.config.indicatorProgressStyle !== 7

        sourceComponent: TaskProgressOverlay {
            pStyle: task.config.indicatorProgressStyle
            pColor: task.config.indicatorProgressColor
            pOpacity: task.config.indicatorProgressOpacity / 100.0
            pThick: task.config.indicatorProgressThickness
            pPosition: task.taskProgress
            panelLocation: task.location
        }
    }

    Loader {
        id: taskVolumeOverlayLoader
        anchors.fill: backgroundFrame
        asynchronous: true
        active: task.hasAudioStream
        source: "TaskVolumeOverlay.qml"
    }

    Loader {
        id: groupExpanderLoader
        asynchronous: true
        active: task.config.groupIconEnabled && !!task.model && task.model.IsWindow && task.model.IsGroupParent
        sourceComponent: Component {
            GroupExpanderOverlay {
                iconBox: taskIconBox
                taskModel: task.model
                tasksRoot: task.tasksRoot
                parent: task
            }
        }
    }

    TaskIconBox {
        id: taskIconBox
        taskItem: task
        tasksRootContext: task.tasksRoot
        labelVisible: label.visible
    }

    Loader {
        id: mediaControllerLoader
        asynchronous: true
        active: !!task.model && task.model.IsWindow && !!task.tasksRoot.mediaRegistry
        source: "TaskMediaController.qml"
        onLoaded: {
            item.taskItem = task;
        }
    }

    Loader {
        id: badgeLoader
        anchors.fill: parent
        asynchronous: true
        active: (task.countEnabled && task.badgeVisible) || (task.audioIndicatorsEnabled && (task.playingAudio || task.muted)) || task.progressRingVisible
        z: 999
        sourceComponent: TaskBadgeOverlay {
            button: taskIconBox.boxRect
            zoom: taskIconBox.zoom
            maxZoom: taskIconBox.maxZoom
            vertical: task.tasksRoot.vertical
            location: task.tasksRoot.effectiveLocation
            highlighted: task.highlighted
            dotMode: task.config.badgeDotMode
            dotThreshold: task.config.badgeDotThreshold
            colorMode: task.config.badgeColorMode
            customColor: task.config.badgeCustomColor
            audioVisible: task.audioIndicatorsEnabled && (task.playingAudio || task.muted)
            muted: task.muted
            audioSize: task.config.audioBadgeSize / 100
            audioColor: task.config.audioBadgeColorMode === 1 ? Kirigami.Theme.highlightColor
                : task.config.audioBadgeColorMode === 2 ? task.config.audioBadgeCustomColor : Kirigami.Theme.textColor
            audioBackground: task.config.audioBadgeBackground
            countVisible: task.countEnabled && task.badgeVisible
            count: task.badgeCount
            progressVisible: task.progressRingVisible
            progress: task.taskProgress
            progressColor: task.config.indicatorProgressColor
            progressOpacity: task.config.indicatorProgressOpacity / 100.0
            urgent: (task.config.badgeHighlightNew && task.hasUnseenNotifications) || !!task.model?.IsDemandingAttention
            onMuteToggled: task.toggleMuted()
        }
    }

    // While the modifiers of this task's shortcut are held: its key, as
    // big as a count badge at rest, centered on the icon at the panel edge
    // (the count badges are on the far side).
    Loader {
        id: numberLoader
        // A keyboard hint, or the Meta+N number.
        readonly property string hint: task.tasksRoot.hintMode ? task.tasksRoot.hintLabel(task.index) : ""
        active: hint !== "" || (task.config.taskEntryShortcuts && task.config.showTaskNumbers && task.index < 9 && (task.tasksRoot.forceTaskNumbers ? TaskEntryShortcuts.badgeText(task.index) !== "" : TaskEntryShortcuts.numbersTarget === task.tasksRoot && TaskEntryShortcuts.shownWhileHeld(task.index)))
        z: 1000
        readonly property rect box: taskIconBox.boxRect
        readonly property real size: Math.max(Math.round(Math.min(box.width, box.height) / 3), Math.round(Kirigami.Units.gridUnit * 0.7))
        // How far it pokes past the icon's edge.
        readonly property real lift: Math.round(size * 0.1)
        readonly property int edge: task.tasksRoot.effectiveLocation
        x: {
            if (edge === PlasmaCore.Types.LeftEdge) return box.x - lift;
            if (edge === PlasmaCore.Types.RightEdge) return box.x + box.width - width + lift;
            return Math.round(box.x + (box.width - width) / 2);
        }
        y: {
            if (edge === PlasmaCore.Types.TopEdge) return box.y - lift;
            if (edge === PlasmaCore.Types.LeftEdge || edge === PlasmaCore.Types.RightEdge)
                return Math.round(box.y + (box.height - height) / 2);
            return box.y + box.height - height + lift;
        }
        sourceComponent: Badge {
            height: numberLoader.size
            colorMode: 4
            number: task.index + 1
            textOverride: numberLoader.hint !== "" ? numberLoader.hint : TaskEntryShortcuts.badgeText(task.index)
            // A soft shadow, as on the audio badge, keeps it apart from any icon.
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowBlur: 0.4
                shadowColor: Qt.rgba(0, 0, 0, 0.6)
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 0
            }
        }
    }

    PlasmaComponents3.Label {
        id: label

        visible: !task.tasksRoot.iconsOnly && !task.model.IsLauncher && (parent.width - taskIconBox.height - Kirigami.Units.smallSpacing) >= LayoutMetrics.spaceRequiredToShowText(task.tasksRoot)

        anchors {
            fill: parent
            leftMargin: LayoutMetrics.leftMargin(task.tasksRoot) + taskIconBox.width + LayoutMetrics.labelMargin
            topMargin: LayoutMetrics.topMargin(task.tasksRoot)
            rightMargin: LayoutMetrics.rightMargin(task.tasksRoot) + task.trailingLabelGap + task.windowCountWidth
            bottomMargin: LayoutMetrics.bottomMargin(task.tasksRoot)
        }

        wrapMode: (maximumLineCount === 1) ?
            Text.NoWrap : Text.Wrap
        elide: Text.ElideRight
        textFormat: Text.PlainText
        verticalAlignment: Text.AlignVCenter
        maximumLineCount: task.config.maxTextLines ||
            undefined
        font.family: task.labelFont.family
        font.pointSize: task.labelFont.pointSize
        font.italic: task.labelFont.italic
        // Task Styling › Main: the active window's title bold, a minimized
        // window's dimmed.
        font.weight: task.model.IsActive && task.config.titleActiveBold ? Font.Bold : task.labelFont.weight
        color: task.model.IsMinimized && task.config.titleMinimizedDimmed ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.textColor

        Accessible.ignored: true

        // use State to avoid unnecessary re-evaluation when the label is invisible
        states: State {
            name: "labelVisible"
            when: label.visible

            PropertyChanges {
                label.text: task.model.display
            }
        }
    }

    PlasmaComponents3.Label {
        id: windowCount
        visible: label.visible && task.showsWindowCount
        anchors {
            right: parent.right
            rightMargin: LayoutMetrics.rightMargin(task.tasksRoot) + task.trailingLabelGap
            verticalCenter: label.verticalCenter
        }
        text: Wrappers.i18nc("Window count on a group button", "(%1)", task.childCount)
        textFormat: Text.PlainText
        font: label.font
        color: label.color
        Accessible.ignored: true
    }

    Component.onCompleted: {
        task.lastSeenCount = task.badgeCount;

        task.completed = true;

        if (task.model && task.model.LauncherUrlWithoutIcon) {
            // Same parameters ContextMenu.query() will use, so the prefetched cache entry actually hits
            DesktopActionsManager.prefetch(task.model.LauncherUrlWithoutIcon,
                task.model.AppPid,
                DesktopActionsManager.shouldShowHistory(task.model.AppPid, task.config.showBrowserHistory),
                task.config.browserHistoryLimit);
        }
    }
    Component.onDestruction: {
        // Same counter moveAnim incremented; task.parent may already be
        // gone while the delegate is being destroyed.
        if (moveAnim.running && task.tasksRoot && task.tasksRoot.taskList) {
            task.tasksRoot.taskList.animationsRunning -= 1;
        }
    }
}
