/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import QtQuick.Effects

import "code/layoutmetrics.js" as LayoutMetrics
import "code/tools.js" as TaskTools

Item {
    id: iconBox

    property var taskItem: null
    property var tasksRootContext: null
    property bool labelVisible: false
    property alias icon: iconWrapper
    property bool active: innerIcon.active

    // Local cached properties for optimization
    readonly property var config: iconBox.tasksRootContext.config
    readonly property var tasksRoot: iconBox.tasksRootContext
    readonly property int location: iconBox.tasksRoot ? iconBox.tasksRoot.effectiveLocation : Plasmoid.location

    readonly property bool _iconsOnly: iconBox.tasksRoot ? iconBox.tasksRoot.iconsOnly : true
    readonly property real _trHeight: iconBox.tasksRoot ? iconBox.tasksRoot.height : 0
    readonly property var _trTaskFrame: iconBox.tasksRoot ? iconBox.tasksRoot.taskFrame : null
    
    // Protection for task context
    readonly property bool _taskHovered: iconBox.taskItem ? iconBox.taskItem.containsMouse : false
    readonly property bool _contextMenuOpen: (iconBox.taskItem && iconBox.taskItem.contextMenu) ? (iconBox.taskItem.contextMenu.status === PlasmaExtras.Menu.Open) : false
    readonly property bool _iconOverflows: iconBox.taskItem ? iconBox.taskItem.iconOverflows : false
    readonly property bool _taskHighlighted: iconBox.taskItem ? iconBox.taskItem.highlighted : false
    readonly property bool _taskHasModel: iconBox.taskItem ? !!iconBox.taskItem.model : false
    readonly property var _iconMask: iconMask

    anchors.centerIn: iconBox._iconsOnly ? parent : undefined
    anchors.top: iconBox._iconsOnly ? undefined : parent.top
    anchors.bottom: iconBox._iconsOnly ? undefined : parent.bottom
    anchors.left: iconBox._iconsOnly ? undefined : parent.left
    
    anchors.topMargin: iconBox._iconsOnly ? 0 : adjustMargin(false, parent.height, LayoutMetrics.topMargin(iconBox.tasksRoot))
    anchors.bottomMargin: iconBox._iconsOnly ? 0 : adjustMargin(false, parent.height, LayoutMetrics.bottomMargin(iconBox.tasksRoot))
    anchors.leftMargin: iconBox._iconsOnly ? 0 : adjustMargin(true, parent.height, LayoutMetrics.leftMargin(iconBox.tasksRoot))

    width: iconBox._iconsOnly ? (parent.width - 2 * Math.max(LayoutMetrics.leftMargin(iconBox.tasksRoot), LayoutMetrics.rightMargin(iconBox.tasksRoot))) : height
    height: iconBox._iconsOnly ? (parent.height - 2 * Math.max(LayoutMetrics.topMargin(iconBox.tasksRoot), LayoutMetrics.bottomMargin(iconBox.tasksRoot))) : undefined

    readonly property int hoveredIndex: iconBox.tasksRoot ? iconBox.tasksRoot.instantHoveredIndex : -1
    readonly property int myIndex: iconBox.taskItem ? iconBox.taskItem.index : -1
    readonly property real hoveredFraction: iconBox.tasksRoot ? iconBox.tasksRoot.instantHoveredFraction : 0.5
    readonly property real virtualCursorIndex: (hoveredIndex !== -1) ? (hoveredIndex + hoveredFraction - 0.5) : -1
    readonly property real distanceToCursor: (virtualCursorIndex !== -1 && myIndex !== -1) ? Math.abs(myIndex - virtualCursorIndex) : -1

    readonly property real zoomMultiplier: {
        if (!iconBox._iconsOnly || !iconBox.config.taskHoverEffect) {
            return 0.0;
        }
        if (iconBox._contextMenuOpen) {
            return 1.0;
        }
        if (iconBox.tasksRoot && iconBox.tasksRoot.currentHoveredTask === iconBox.taskItem) {
            if (iconBox.tasksRoot.isTooltipHovered || iconBox.tasksRoot.instantHoveredIndex === -1) {
                return 1.0;
            }
        }
        if (hoveredIndex === -1 || myIndex === -1) {
            return 0.0;
        }

        if (iconBox.config.taskHoverEffectStyle !== 1) {
            return (hoveredIndex === myIndex) ? 1.0 : 0.0;
        }

        if (distanceToCursor <= 0.5) {
            return 1.0 - distanceToCursor;
        } else if (distanceToCursor < 1.5) {
            return 0.5 * (1.5 - distanceToCursor);
        }
        return 0.0;
    }

    property int growSize: Math.round(iconBox.zoomMultiplier * iconBox.config.iconZoomFactor)
    readonly property real pressAmount: iconBox.taskItem ? iconBox.taskItem.pressAmount : 0
    // Stylization under Task Styling: the icon drawn in one style for the
    // whole panel (IconStylizer).
    readonly property bool stylized: iconBox.config.iconStylization > 0
    // "Active task in color": the active window's icon in its colors. In
    // Monochrome, it shows as it is; Outline and Lines keep its drawing, in
    // the icon's average color (unless the colorization already gives every
    // icon its own color).
    readonly property bool activeInColor: iconBox.stylized && iconBox.config.iconActiveInColor
        && iconBox._taskHasModel && !!iconBox.taskItem.model.IsActive
    readonly property bool plainWhileStylized: iconBox.activeInColor && iconBox.config.iconStylization === 3
    // Task Styling › Main: an inactive or minimized task's icon dimmed, in both
    // modes; the button under the cursor shows it as it is.
    readonly property real iconOpacity: {
        if (!iconBox._taskHasModel || iconBox.taskItem.highlighted)
            return 1;
        const model = iconBox.taskItem.model;
        if (model.IsLauncher || model.IsActive || model.IsDemandingAttention || model.IsStartup)
            return 1;
        const dimmed = model.IsMinimized ? iconBox.config.iconMinimized : iconBox.config.iconInactive;
        return dimmed ? 0.5 : 1;
    }

    readonly property bool isParabolicTracking: iconBox.config.taskHoverEffectStyle === 1 && iconBox.tasksRoot && iconBox.tasksRoot.instantHoveredIndex !== -1 && iconBox.myIndex !== -1 && !(iconBox._taskHasModel && iconBox.taskItem.model.IsStartup)

    Behavior on growSize {
        NumberAnimation {
            duration: iconBox.isParabolicTracking ? 30 : iconBox.config.iconZoomDuration
            easing.type: Easing.InOutQuad
        }
    }

    // This box (the button's content area, unzoomed) in the task's
    // coordinates, and the icon's hover zoom; badges are placed from these.
    readonly property rect boxRect: Qt.rect(iconBox.x, iconBox.y, iconBox.width, iconBox.height)
    readonly property real zoom: zoomScale.xScale
    readonly property real maxZoom: iconBox._iconsOnly && iconBox.config.taskHoverEffect
                                    ? 1 + iconBox.config.iconZoomFactor / Math.max(1, iconBox.height) : 1

    // How far the fully zoomed icon reaches past its task button on the
    // side away from the panel edge (negative while it stays inside); the
    // tooltip keeps its distance from whichever is further out.
    readonly property real zoomedOverflow: iconBox.overflowAt(iconBox.maxZoom)
    // The same at the zoom of the moment, as the icon grows and shrinks.
    readonly property real overflow: iconBox.overflowAt(iconBox.zoom)

    // Zoomed out past the panel, over whatever is behind it (a window, the
    // wallpaper), the icon casts a shadow, growing with how far it reaches
    // out: up to a fifth of the icon. Only that icon gets the shadow's layer.
    readonly property real shadowStrength: iconBox._iconsOnly
        ? Math.max(0, Math.min(1, iconBox.overflow / Math.max(1, iconWrapper.iconSize * 0.2))) : 0
    readonly property bool castsShadow: iconBox._iconOverflows || iconBox.shadowStrength > 0
    readonly property real shadowOpacity: iconBox._iconOverflows ? 1 : iconBox.shadowStrength

    function overflowAt(s: real): real {
        const vertical = iconBox.location === PlasmaCore.Types.LeftEdge || iconBox.location === PlasmaCore.Types.RightEdge
            || (iconBox.location === PlasmaCore.Types.Floating && iconBox.tasksRoot && iconBox.tasksRoot.vertical);
        const button = iconBox.parent;
        if (!button)
            return 0;
        if (vertical) {
            const ox = zoomScale.origin.x;
            if (iconBox.location === PlasmaCore.Types.RightEdge)
                return -(iconBox.x + ox + (iconWrapper.x - ox) * s);
            return iconBox.x + ox + (iconWrapper.x + iconWrapper.width - ox) * s - button.width;
        }
        const oy = zoomScale.origin.y;
        if (iconBox.location === PlasmaCore.Types.TopEdge)
            return iconBox.y + oy + (iconWrapper.y + iconWrapper.height - oy) * s - button.height;
        return -(iconBox.y + oy + (iconWrapper.y - oy) * s);
    }

    transform: [
        // The attention jump goes away from the panel's edge.
        Translate {
            id: attentionTranslate
            readonly property point away: {
                if (iconBox.location === PlasmaCore.Types.TopEdge) return Qt.point(0, 1);
                if (iconBox.location === PlasmaCore.Types.LeftEdge) return Qt.point(1, 0);
                if (iconBox.location === PlasmaCore.Types.RightEdge) return Qt.point(-1, 0);
                return Qt.point(0, -1);
            }
            property real jump: 0
            x: away.x * jump
            y: away.y * jump
        },
        Scale {
            id: zoomScale
            origin.x: {
                if (iconBox.config.iconScaleFromEdge) {
                    if (iconBox.location === PlasmaCore.Types.LeftEdge) return iconBox.icon.x;
                    if (iconBox.location === PlasmaCore.Types.RightEdge) return iconBox.icon.x + iconBox.icon.width;
                    if (iconBox.location === PlasmaCore.Types.Floating && iconBox.tasksRoot && iconBox.tasksRoot.vertical) return iconBox.icon.x;
                }
                return iconBox.width / 2;
            }
            origin.y: {
                if (iconBox.config.iconScaleFromEdge) {
                    if (iconBox.location === PlasmaCore.Types.TopEdge) return iconBox.icon.y;
                    if (iconBox.location === PlasmaCore.Types.BottomEdge) return iconBox.icon.y + iconBox.icon.height;
                    if (iconBox.location === PlasmaCore.Types.Floating && (!iconBox.tasksRoot || !iconBox.tasksRoot.vertical)) return iconBox.icon.y + iconBox.icon.height;
                }
                return iconBox.height / 2;
            }
            // The hover zoom, and a press: icons-only, the icon (and the
            // badges, which follow `zoom`) shrinks a little on a click.
            xScale: (1 + (iconBox.growSize / Math.max(1, iconBox.height)))
                * (iconBox._iconsOnly ? 1 - 0.1 * iconBox.pressAmount : 1)
            yScale: xScale
        }
    ]

    SequentialAnimation {
        id: attentionAnimation
        running: iconBox._taskHasModel && iconBox.taskItem.model.IsDemandingAttention && iconBox._iconsOnly && iconBox.config.animateAttentionStatus && !iconBox._taskHighlighted
        loops: Animation.Infinite
        onRunningChanged: if (!running) attentionTranslate.jump = 0

        NumberAnimation {
            target: attentionTranslate
            property: "jump"
            to: Kirigami.Units.gridUnit / 3.5
            duration: 300
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: attentionTranslate
            property: "jump"
            to: 0
            duration: 400
            easing.type: Easing.OutBounce
        }
        PauseAnimation {
            duration: 1500
        }
    }

    function adjustMargin(isVertical: bool, size: real, margin: real): real {
        if (!size) {
            return margin;
        }

        var margins = isVertical ? LayoutMetrics.horizontalMargins(iconBox.tasksRoot) : LayoutMetrics.verticalMargins(iconBox.tasksRoot);
        if ((size - margins) < Kirigami.Units.iconSizes.small) {
            return Math.ceil((margin * (Kirigami.Units.iconSizes.small / size)) / 2);
        }

        return margin;
    }

    Item {
        id: iconWrapper
        
        property bool sizeOverride: iconBox.config.iconSizeOverride
        property int fixedSize: iconBox.config.iconSizePx
        property real iconScale: iconBox.config.iconScale / 100
        property bool scaleFromEdge: iconBox.config.iconScaleFromEdge
        property int edgeOffset: iconBox.config.iconEdgeOffset

        readonly property int baseWidth: (sizeOverride ? fixedSize : (parent.width * iconScale))
        readonly property int baseHeight: (sizeOverride ? fixedSize : (parent.height * iconScale))
        readonly property int iconSize: Math.min(baseWidth, baseHeight)
        readonly property real edgeMarginH: scaleFromEdge ? edgeOffset : (parent.width - iconSize) / 2
        readonly property real edgeMarginV: scaleFromEdge ? edgeOffset : (parent.height - iconSize) / 2

        width: iconSize
        height: iconSize

        x: {
            if (iconBox.location === PlasmaCore.Types.LeftEdge || (iconBox.location === PlasmaCore.Types.Floating && iconBox.tasksRoot && iconBox.tasksRoot.vertical)) return edgeMarginH;
            if (iconBox.location === PlasmaCore.Types.RightEdge) return parent.width - width - edgeMarginH;
            return (parent.width - width) / 2;
        }

        y: {
            if (iconBox.location === PlasmaCore.Types.TopEdge) return edgeMarginV;
            if (iconBox.location === PlasmaCore.Types.BottomEdge || (iconBox.location === PlasmaCore.Types.Floating && (!iconBox.tasksRoot || !iconBox.tasksRoot.vertical))) return parent.height - height - edgeMarginV;
            return (parent.height - height) / 2;
        }

        readonly property int maxZoom: iconBox.config.iconZoomFactor
        // A replacement icon is drawn at 48 px at least and scaled down: a
        // theme's small sizes of an icon can be another drawing (Breeze's
        // 16 and 22 px folders are flat line icons) and aren't scaled up,
        // so a replacement would show as a smaller line drawing on a thin
        // panel. An app's own icon follows the theme as the system does.
        readonly property bool replaced: iconBox._taskHasModel && iconBox.taskItem.iconReplacement !== ""
        readonly property int targetRenderSize: Math.max(iconBox.growSize > 0 ? (iconSize + maxZoom) : iconSize, replaced ? 48 : 0)

        Item {
            id: renderScaleItem
            anchors.centerIn: parent
            width: parent.targetRenderSize
            height: parent.targetRenderSize
            scale: parent.iconSize / Math.max(1, parent.targetRenderSize)

            Kirigami.Icon {
                id: innerIcon
                anchors.fill: parent

                roundToIconSize: false
                // Not the icon's "active" variant: it switches at once. The
                // brightening, when on, fades in instead (the effect below).
                active: false
                // Classic mode dims a minimized window's icon with its title.
                // A stylized icon is drawn by the stylizer instead.
                opacity: iconBox.stylized && !iconBox.plainWhileStylized ? 0 : iconBox.iconOpacity
                Behavior on opacity {
                    enabled: iconBox.stylized
                    NumberAnimation { duration: Kirigami.Units.longDuration }
                }

                source: iconBox._taskHasModel ? iconBox.taskItem.iconSource : ""

                // Task Styling › Effects: brighter under the cursor, faded in.
                property real hoverBrightness: iconBox.config.iconHoverBrighten && iconBox._taskHighlighted ? 0.2 : 0
                Behavior on hoverBrightness {
                    NumberAnimation { duration: Kirigami.Units.longDuration }
                }

                layer.enabled: iconBox.castsShadow || iconBox.config.clipIconToShape || hoverBrightness > 0
                layer.smooth: true
                layer.effect: MultiEffect {
                    brightness: innerIcon.hoverBrightness
                    maskEnabled: iconBox.config.clipIconToShape
                    maskSource: iconBox._iconMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0

                    shadowEnabled: iconBox.castsShadow
                    shadowBlur: 0.6
                    shadowOpacity: iconBox.shadowOpacity
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                    shadowColor: Qt.rgba(0, 0, 0, 0.8)
                    autoPaddingEnabled: true
                }
            }

            Rectangle {
                id: iconBackgroundCard
                anchors.fill: innerIcon
                radius: (iconBox.config.iconClipRadius / 200) * Math.min(innerIcon.width, innerIcon.height)
                antialiasing: true
                color: {
                    const mode = iconBox.config.clipIconBackgroundColorMode;
                    if (mode === 1) {
                        const domColor = iconColorsLoader.item ? (iconColorsLoader.item as Kirigami.ImageColors).dominant : "transparent";
                        return TaskTools.harmonizeIconColor(domColor, domColor, Kirigami.Theme.backgroundColor, false);
                    } else if (mode === 2) {
                        const avgColor = iconColorsLoader.item ? TaskTools.getAveragePaletteColor((iconColorsLoader.item as Kirigami.ImageColors).palette, (iconColorsLoader.item as Kirigami.ImageColors).average) : "transparent";
                        const domColor = iconColorsLoader.item ? (iconColorsLoader.item as Kirigami.ImageColors).dominant : "transparent";
                        return TaskTools.harmonizeIconColor(avgColor, domColor, Kirigami.Theme.backgroundColor, true);
                    } else if (mode === 3) {
                        return Kirigami.Theme.highlightColor;
                    }
                    return iconBox.config.clipIconBackgroundColor;
                }
                // A stylized icon draws its own (IconStylizer).
                visible: iconBox.config.clipIconToShape && iconBox.config.clipIconBackgroundEnabled
                opacity: iconBox.stylized && !iconBox.plainWhileStylized ? 0 : iconBox.config.clipIconBackgroundOpacity / 100
                z: -1
            }

            Loader {
                anchors.fill: innerIcon
                active: iconBox.stylized
                sourceComponent: IconStylizer {
                    // The same shadow as the plain icon's (above).
                    layer.enabled: iconBox.castsShadow
                    layer.smooth: true
                    // With the room around the icon, where lines along its edge are.
                    layer.sourceRect: Qt.rect(-margin, -margin, width + 2 * margin, height + 2 * margin)
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowBlur: 0.6
                        shadowOpacity: iconBox.shadowOpacity
                        shadowColor: Qt.rgba(0, 0, 0, 0.8)
                        autoPaddingEnabled: true
                    }
                    opacity: iconBox.plainWhileStylized ? 0 : iconBox.iconOpacity
                    Behavior on opacity {
                        NumberAnimation { duration: Kirigami.Units.longDuration }
                    }
                    source: innerIcon.source
                    colorsSource: iconBox.taskItem.iconColorsSource
                    colorsProbe: iconBox.taskItem.iconColorsProbe
                    style: iconBox.config.iconStylization
                    sensitivity: iconBox.config.iconOutlineSensitivity / 100
                    thickness: iconBox.config.iconLinesThickness / 100
                    contrast: iconBox.config.iconMonochromeContrast / 100
                    colorization: iconBox.activeInColor && iconBox.config.iconColorization < 3 ? 4 : iconBox.config.iconColorization
                    customColor: iconBox.config.iconColorizationColor
                    hoverHighlight: iconBox.config.iconHoverHighlight
                    hoverCustomColor: iconBox.config.iconHoverHighlightColor
                    lightSpace: iconBox.tasksRoot
                    pointerInside: !!iconBox.tasksRoot && iconBox.tasksRoot.pointerInside
                    pointerPosition: iconBox.tasksRoot ? iconBox.tasksRoot.pointerPosition : Qt.point(0, 0)
                    clipToShape: iconBox.config.clipIconToShape
                    cornerRadius: iconBox.config.iconClipRadius / 200
                    backingVisible: iconBackgroundCard.visible
                    backingColor: iconBackgroundCard.color
                    backingOpacity: iconBox.config.clipIconBackgroundOpacity / 100
                }
            }
        }
    }

    Rectangle {
        id: iconMask
        x: -9999
        y: -9999
        width: innerIcon.width
        height: innerIcon.height
        radius: (iconBox.config.iconClipRadius / 200) * Math.min(innerIcon.width, innerIcon.height)
        color: "black"
        visible: true
        antialiasing: true
        layer.enabled: true
        layer.smooth: true
    }

    Loader {
        id: iconColorsLoader
        // ImageColors is a heavy C++ component that parses the icon. To prevent memory and CPU waste,
        // we only activate this Loader when shape clipping is enabled, background card is enabled,
        // and a dynamic color extraction mode (dominant or average) is selected.
        active: iconBox.config.clipIconToShape && iconBox.config.clipIconBackgroundEnabled && (iconBox.config.clipIconBackgroundColorMode === 1 || iconBox.config.clipIconBackgroundColorMode === 2)
        // See Task.iconColorsSource.
        sourceComponent: Kirigami.ImageColors {
            id: backingColors
            source: iconBox._taskHasModel ? iconBox.taskItem.iconColorsSource : ""
            readonly property Connections probeChanges: Connections {
                target: iconBox._taskHasModel ? iconBox.taskItem.iconColorsProbe : null
                function onValidChanged(): void { backingColors.update(); }
                function onSourceChanged(): void { backingColors.update(); }
            }
        }
    }

    Loader {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        // A startup from another instance's launch stays visible where this
        // instance pins the same app (see the task filter), but without feedback.
        active: !!(iconBox._taskHasModel && iconBox.taskItem.model.IsStartup) && !(iconBox.tasksRoot && iconBox.tasksRoot.isForeignStartup(true, iconBox.taskItem.model.LauncherUrlWithoutIcon, iconBox.taskItem.model.AppId || ""))
        sourceComponent: iconBox.tasksRoot ? iconBox.tasksRoot.busyIndicator : null
    }

    states: [
        // A launcher's button is only its icon, with the button's margins on
        // both sides: centered, not kept left as for a title next to it.
        State {
            name: "launcher"
            when: !iconBox._iconsOnly && iconBox._taskHasModel && iconBox.taskItem.model.IsLauncher
            AnchorChanges {
                target: iconBox
                anchors.left: undefined
                anchors.horizontalCenter: iconBox.parent.horizontalCenter
            }
            PropertyChanges {
                iconBox.anchors.leftMargin: 0
            }
        },
        State {
            name: "standalone"
            when: !iconBox._iconsOnly && !iconBox.labelVisible && iconBox.taskItem && iconBox.taskItem.parent && iconBox._taskHasModel && !iconBox.taskItem.model.IsLauncher
            PropertyChanges {
                iconBox.anchors.leftMargin: 0
                iconBox.width: Math.min(iconBox.taskItem.parent.minimumWidth, iconBox._trHeight) - adjustMargin(true, iconBox.taskItem.width, iconBox._trTaskFrame ? iconBox._trTaskFrame.margins.left : 0) - adjustMargin(true, iconBox.taskItem.width, iconBox._trTaskFrame ? iconBox._trTaskFrame.margins.right : 0)
            }
        }
    ]
}
