/*
    SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2025 SushiTrash <strash137@gmail.com>
    SPDX-FileCopyrightText: 2023-2024 Fushan Wen <qydwhotmail@gmail.com>
    SPDX-FileCopyrightText: 2024 Vlad Zahorodnii <vlad.zahorodnii@kde.org>
    SPDX-FileCopyrightText: 2024 ivan tkachenko <me@ratijas.tk>
    SPDX-FileCopyrightText: 2020-2023 Nate Graham <nate@kde.org>
    SPDX-FileCopyrightText: 2022-2023 Alexandra <alexankitty@gmail.com>
    SPDX-FileCopyrightText: 2023 Akseli Lahtinen <akselmo@akselmo.dev>
    SPDX-FileCopyrightText: 2023 Marco Martin <notmart@gmail.com>
    SPDX-FileCopyrightText: 2023 Niccolò Venerandi <niccolo@venerandi.com>
    SPDX-FileCopyrightText: 2017 Roman Gilg <subdiff@gmail.com>
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2014 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2013 Sebastian Kügler <sebas@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick.Effects 
import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

import "code/singletones"

Item {
    id: root
    
    // Cached configuration property for optimization
    readonly property var config: Plasmoid.configuration

    // Cached delegate properties for performance optimization
    readonly property bool showThumbnails: toolTipDelegate ? toolTipDelegate.showThumbnails : false
    readonly property bool isWin: toolTipDelegate ? toolTipDelegate.isWin : false
    readonly property bool isGroup: toolTipDelegate ? toolTipDelegate.isGroup : false
    readonly property var parentTask: toolTipDelegate ? toolTipDelegate.parentTask : null
    readonly property bool isLauncher: toolTipDelegate ? toolTipDelegate.isLauncher : false
    readonly property var icon: toolTipDelegate ? toolTipDelegate.icon : null
    readonly property var thumbnailCache: toolTipDelegate ? toolTipDelegate.thumbnailCache : null
    readonly property int tooltipInstanceMaximumWidth: toolTipDelegate ? toolTipDelegate.tooltipInstanceMaximumWidth : Kirigami.Units.gridUnit * 14
    readonly property int tooltipThumbnailHeight: toolTipDelegate ? toolTipDelegate.tooltipThumbnailHeight
        : Math.round(tooltipInstanceMaximumWidth / Math.max(4 / 3, Math.min(21 / 9, Screen.width / Screen.height)))
    // The window this instance previews; sizes the thumbnail in window aspect mode.
    property rect windowGeometry: Qt.rect(0, 0, 0, 0)

    implicitWidth: mainLayout.implicitWidth
    implicitHeight: mainLayout.implicitHeight

    readonly property alias isHovered: rootHover.hovered

    required property var toolTipDelegate
    required property var tasksModel
    property var mediaRegistry
    // Set in a group tooltip for a window whose process has other windows in
    // the group too: its media controls are in the group's shared panel.
    property bool sharesProcess: false

    property var explicitWinId: undefined
    readonly property var currentWinId: explicitWinId !== undefined ? explicitWinId : (toolTipDelegate.windows && root.index < toolTipDelegate.windows.length ? toolTipDelegate.windows[root.index] : undefined)


    readonly property bool useOverlayStyle: root.showThumbnails

    HoverHandler {
        id: rootHover
    }

    PlasmaExtras.Highlight {
        anchors.fill: parent
        anchors.margins: -Kirigami.Units.smallSpacing / 2
        visible: (root.isHovered || (root.isGroup && root.isWindowActive)) && !root.showThumbnails
        opacity: root.isHovered ? 1.0 : (root.isWindowActive ? 0.6 : 0.0)

        pressed: (textModeMouseArea.item as MouseArea)?.containsPress ?? false
        hovered: true
        z: -1
    }

    // Mouse Interaction for Text Mode (when thumbnails hidden)
    Loader {
        id: textModeMouseArea
        anchors.fill: parent
        active: !root.showThumbnails && root.isWin
        sourceComponent: ToolTipWindowMouseArea {
            rootTask: root.parentTask
            modelIndex: root.submodelIndex
            winId: root.currentWinId
            globalHovered: rootHover.hovered
            tasksModel: root.tasksModel
            toolTipDelegate: root.toolTipDelegate
        }
    }

    required property int index
    required property var submodelIndex
    required property int appPid
    property string appId: ""
    required property string display
    required property bool isMinimized
    required property bool isWindowActive

    readonly property string calculatedAppName: toolTipDelegate.appNameFromTitle(display)

    readonly property string title: {
        if (!root.isWin) {
            return toolTipDelegate.genericName;
        }

        let text = display;
        if (root.isGroup && text === "") {
            return "";
        }

        let counter = "";
        const counterMatch = text.match(/\s*<\d+>$/);
        if (counterMatch) {
            counter = counterMatch[0];
            text = text.replace(/\s*<\d+>$/, "");
        }

        const appName = root.calculatedAppName;
        if (appName && appName.length > 0) {
            const escapedAppName = appName.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
            const cleanupRegex = new RegExp(`\\s+(?:—|-|–)\\s+${escapedAppName}.*$`, "i");

            if (text.match(cleanupRegex)) {
                text = text.replace(cleanupRegex, "");
            } else {
                 const greedyMatch = text.match(/.*(?=\s+(—|-|–))/);
                 if (greedyMatch) {
                     text = greedyMatch[0];
                 }
            }
        } else {
            const greedyMatch = text.match(/.*(?=\s+(—|-|–))/);
            if (greedyMatch) {
                text = greedyMatch[0];
            }
        }

        if (text === "") {
            text = "‒";
        }

        return text + counter;
    }

    // Media Controller Loader
    Loader {
        id: mediaControllerLoader
        // Lazy load the backend media controller only when media controls are enabled in settings
        active: root.config && root.config.showMediaControls && !root.sharesProcess
        sourceComponent: ToolTipMediaController {
            toolTipDelegate: root.toolTipDelegate
            appPid: root.appPid
            appId: root.appId
            title: root.title
            mediaRegistry: root.mediaRegistry
            index: root.index
            // Another window of the group may be what the player really
            // belongs to (see ToolTipMediaController.showPlayerControls).
            strictPlayer: root.toolTipDelegate.isGroup
        }
    }

    readonly property var mediaController: mediaControllerLoader.item
    // -1: as the audio mark on buttons, which these controls were tied to before.
    readonly property bool volumeControlsEnabled: root.config.tooltipVolumeControls < 0 ? root.config.indicateAudioStreams : root.config.tooltipVolumeControls === 1

    // Bridge Properties to maintain full compatibility with visual overlays and controllers
    readonly property var playerData: mediaController ? mediaController.playerData : null
    readonly property bool titleIncludesTrack: mediaController ? mediaController.titleIncludesTrack : false
    readonly property bool isWebBrowser: {
        void DesktopActionsManager.revision;
        return root.toolTipDelegate ? DesktopActionsManager.categoriesFor(root.toolTipDelegate.launcherUrl).includes("WebBrowser") : false;
    }
    

    readonly property bool controlsAreEffective: mediaController ? mediaController.controlsAreEffective : false
    readonly property bool showOwnControls: !root.sharesProcess && root.controlsAreEffective

    // In a group whose windows share a process the controls are in the
    // shared panel; this window only gets a speaker badge, and only when a
    // stream can actually be pinned to it (see MediaRegistry.streamsForWindow).
    readonly property var windowStreams: {
        if (!root.sharesProcess || !root.showThumbnails || !root.mediaRegistry || !root.config.showMediaControls || !root.volumeControlsEnabled) {
            return [];
        }
        void root.mediaRegistry.revision;
        return root.mediaRegistry.streamsForWindow(root.appId, root.appPid, root.toolTipDelegate.appName, root.currentWinId, root.display);
    }
    readonly property bool windowPlaying: windowStreams.some(stream => !stream.corked)
    readonly property bool windowMuted: windowStreams.length > 0 && windowStreams.every(stream => stream.muted)

    ColumnLayout {
        id: mainLayout
        width: parent.width
        spacing: Kirigami.Units.smallSpacing


        Layout.margins: 0
    
    RowLayout {
        id: header
        visible: !root.useOverlayStyle
        Layout.preferredHeight: implicitHeight // Ensure height propagates to root
        spacing: Kirigami.Units.smallSpacing

        Layout.maximumWidth: root.tooltipInstanceMaximumWidth
        Layout.minimumWidth: Kirigami.Units.gridUnit * 12
        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        Layout.margins: root.showThumbnails ? Kirigami.Units.mediumSpacing : Kirigami.Units.smallSpacing
        Layout.fillWidth: true

        Kirigami.Icon {
            source: root.icon
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            Layout.alignment: Qt.AlignVCenter
            visible: !root.showThumbnails && root.isWin
        }

        ColumnLayout {
            spacing: 0
            
            Layout.fillWidth: true
            Layout.preferredWidth: 0 
            Layout.minimumWidth: 0 

            PlasmaComponents3.Label {
                id: winTitle
                maximumLineCount: 1
                
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                elide: Text.ElideRight
                
                text: root.display
                visible: text.length !== 0
                textFormat: Text.PlainText
            }
        }



        PlasmaComponents3.ToolButton {
            id: closeButton
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            visible: root.isWin && (root.showThumbnails || root.isHovered)
            icon.name: "window-close"
            icon.width: !root.showThumbnails ? Kirigami.Units.iconSizes.small : undefined
            icon.height: !root.showThumbnails ? Kirigami.Units.iconSizes.small : undefined
            onClicked: {
                if (root.parentTask && root.parentTask.tasksRoot) {
                    root.parentTask.tasksRoot.cancelHighlightWindows();
                }
                root.tasksModel.requestClose(root.submodelIndex);
            }
        }
    }

    // LIST MEDIA CONTROLS (Only visible in Text Mode)
    Loader {
        id: textModeControlsLoader
        Layout.fillWidth: true
        Layout.maximumWidth: root.tooltipInstanceMaximumWidth
        Layout.topMargin: -Kirigami.Units.smallSpacing // Tighter spacing to header
        
        active: !root.showThumbnails && root.showOwnControls
        visible: active
        
        sourceComponent: ToolTipMediaControls {
            mediaController: root.mediaController
        }
    }

    Item {
        id: thumbnailSourceItem

        readonly property int targetWidth: root.toolTipDelegate ? root.toolTipDelegate.thumbnailWidthFor(root.windowGeometry) : root.tooltipInstanceMaximumWidth
        readonly property int targetHeight: root.tooltipThumbnailHeight

        Layout.preferredWidth: root.showThumbnails ? targetWidth : 0
        Layout.preferredHeight: root.showThumbnails ? targetHeight : 0

        Layout.alignment: Qt.AlignCenter
        clip: false
        
        visible: root.isWin && root.config.showToolTips && root.showThumbnails

        // Or a file dragged over it.
        readonly property bool thumbnailAreaHovered: thumbnailHoverHandler.hovered || ((hoverHandler.item as ToolTipWindowMouseArea)?.dragHovered ?? false)
        // Gap between the window image and the thumbnail's edge, just enough
        // for the hover highlight to show around the image.
        readonly property int imageInset: Math.round(Kirigami.Units.smallSpacing / 2)

        HoverHandler {
            id: thumbnailHoverHandler
        }

        PlasmaExtras.Highlight {
            anchors.fill: hoverHandler
            
            // Use opacity for smooth transition matching the player controls
            opacity: thumbnailSourceItem.thumbnailAreaHovered ? 1.0 : ((root.isGroup && root.isWindowActive) ? 0.6 : 0.0)
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }
            
            visible: opacity > 0 // Optimization
            
            pressed: (hoverHandler.item as MouseArea)?.containsPress ?? false
            hovered: true
        }

        readonly property bool showIcon: Qt.platform.pluginName === "wayland" || root.isMinimized || (pipeWireLoader.item !== null && pipeWireLoader.item !== undefined)

        Loader {
            id: thumbnailLoader
            active: root.showThumbnails && !root.isLauncher && !albumArtImage.visible && (Number.isInteger(root.currentWinId) || pipeWireLoader.pipeWireItem && !pipeWireLoader.pipeWireItem.hasThumbnail) && root.index !== -1
            asynchronous: true
            
            visible: active
            
            anchors.fill: hoverHandler
            anchors.margins: thumbnailSourceItem.imageInset

            source: thumbnailLoader.active && !thumbnailSourceItem.showIcon ? "X11Thumbnail.qml" : ""
            sourceComponent: thumbnailLoader.active && thumbnailSourceItem.showIcon ? iconItem : null

            Binding {
                target: (thumbnailLoader.item && String(thumbnailLoader.source).indexOf("X11Thumbnail.qml") !== -1) ? thumbnailLoader.item : null
                property: "winId"
                value: Number.isInteger(root.currentWinId) ? root.currentWinId : 0
            }

            Component {
                id: iconItem
                Kirigami.Icon {
                    id: realIconItem
                    source: root.icon
                    animated: false
                    visible: valid
                    
                    // Avoid flashing the fallback while the PipeWire stream starts normally.
                    property bool thumbnailReady: pipeWireLoader.active && pipeWireLoader.pipeWireItem && pipeWireLoader.pipeWireItem.hasThumbnail
                    property bool fallbackDelayElapsed: false
                    opacity: thumbnailReady || !fallbackDelayElapsed ? 0 : 1
                    
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.gridUnit 

                    // Smooth fade out when thumbnail appears
                    Behavior on opacity {
                        NumberAnimation {
                            duration: Kirigami.Units.longDuration
                            easing.type: Easing.OutCubic
                        }
                    }

                    Timer {
                        interval: Kirigami.Units.humanMoment
                        running: !realIconItem.thumbnailReady && !realIconItem.fallbackDelayElapsed
                        onTriggered: realIconItem.fallbackDelayElapsed = true
                    }

                    Connections {
                        target: root
                        function onCurrentWinIdChanged(): void {
                            realIconItem.fallbackDelayElapsed = false;
                        }
                    }
                }
            }
        }

        Loader {
            id: pipeWireLoader
            readonly property PipeWireThumbnail pipeWireItem: item as PipeWireThumbnail
            anchors.fill: hoverHandler
            anchors.margins: thumbnailLoader.anchors.margins

            active: root.showThumbnails && !root.isLauncher && !albumArtImage.visible && Qt.platform.pluginName === "wayland" && root.index !== -1
            asynchronous: true
            source: "PipeWireThumbnail.qml"

            Binding {
                target: pipeWireLoader.item
                property: "winId"
                value: root.currentWinId
            }

            Timer {
                id: captureTimer
                interval: 400 
                repeat: false
                running: pipeWireLoader.status === Loader.Ready 
                         && pipeWireLoader.item 
                         && pipeWireLoader.pipeWireItem.hasThumbnail
                         && root.currentWinId !== undefined
                
                onTriggered: {
                    if (pipeWireLoader.item) {
                        if (pipeWireLoader.pipeWireItem.width <= 0 || pipeWireLoader.pipeWireItem.height <= 0) return;
                        pipeWireLoader.pipeWireItem.grabToImage(function(result) {
                            if (result && root.currentWinId) {
                                root.toolTipDelegate.cacheThumbnail(root.currentWinId, result);
                            }
                        }, Qt.size(pipeWireLoader.pipeWireItem.width, pipeWireLoader.pipeWireItem.height));
                    }
                }
            }
        }
        
        // Placeholder image showing the cached thumbnail while the live stream initializes
        Image {
             id: cachedThumbnail
             anchors.fill: hoverHandler
             anchors.margins: thumbnailLoader.anchors.margins
             
             // Access .url from the stored { result, stamp } cache entry; stale entries (>TTL) are ignored
             source: {
                 const entry = root.currentWinId ? root.thumbnailCache[root.currentWinId] : null;
                 if (!entry) return "";
                 if (Date.now() - entry.stamp > root.toolTipDelegate.thumbnailCacheTtlMs) return "";
                 return entry.result.url;
             }
             
             readonly property bool liveThumbnailReady: pipeWireLoader.active && pipeWireLoader.pipeWireItem && pipeWireLoader.pipeWireItem.hasThumbnail
             
             visible: !liveThumbnailReady && status === Image.Ready
             
             asynchronous: false
             fillMode: Image.PreserveAspectFit
             cache: false
        }

        Image {
            id: albumArtImage
            // A browser window's thumbnail shows the page, not the player:
            // the cover replaces it only when the title shows the track.
            readonly property bool available: (status === Image.Ready || status === Image.Loading) && (!(root.toolTipDelegate.isGroup || root.isWebBrowser) || root.titleIncludesTrack)

            anchors.fill: hoverHandler
            anchors.margins: thumbnailSourceItem.imageInset
            sourceSize: Qt.size(parent.width, parent.height)

            asynchronous: true
            source: root.playerData?.artUrl ?? ""
            fillMode: Image.PreserveAspectFit
            visible: available
        }

        Loader {
            id: hoverHandler
            active: root.index !== -1
            anchors.fill: parent
            sourceComponent: ToolTipWindowMouseArea {
                rootTask: root.parentTask
                modelIndex: root.submodelIndex
                winId: root.currentWinId
                globalHovered: rootHover.hovered
                tasksModel: root.tasksModel
                toolTipDelegate: root.toolTipDelegate
            }
        }

        // Where the window image actually is. In screen aspect mode the box
        // has the screen's proportions and a narrower or wider window is
        // letterboxed inside it; the title, close button and media controls
        // belong on the image, not on the empty bands beside it.
        Item {
            id: thumbnailContentArea
            readonly property rect geometry: root.windowGeometry
            readonly property bool fitsWindow: root.isWin && !albumArtImage.visible && geometry.width > 0 && geometry.height > 0
            readonly property real margin: thumbnailSourceItem.imageInset
            readonly property real innerWidth: Math.max(0, parent.width - 2 * margin)
            readonly property real innerHeight: Math.max(0, parent.height - 2 * margin)
            readonly property real ratio: fitsWindow ? geometry.width / geometry.height
                : (innerHeight > 0 ? innerWidth / innerHeight : 1)

            anchors.centerIn: parent
            width: Math.min(innerWidth, innerHeight * ratio) + 2 * margin
            height: Math.min(innerHeight, innerWidth / ratio) + 2 * margin
        }

        // Overlay Media Controls (Ghost Controls)
        Loader {
            id: overlayControlsLoader
            active: root.showThumbnails && root.config.mediaControlsLocation === 0 && root.showOwnControls
            visible: active
            
            z: 2002 
            
            anchors.bottom: thumbnailContentArea.bottom
            anchors.horizontalCenter: thumbnailContentArea.horizontalCenter
            anchors.margins: Kirigami.Units.smallSpacing
            width: thumbnailContentArea.width - (anchors.margins * 2)
            
            sourceComponent: ToolTipMediaOverlay {
                mediaController: root.mediaController
                hoveredState: thumbnailSourceItem.thumbnailAreaHovered
            }
        }

        // Title Overlay (Top-Left)
        Item {
            id: titleOverlayContainer
            z: 9999
            visible: root.useOverlayStyle && root.isWin && (titleOverlayLabel.text.length > 0 || speakerBadge.visible)
            
            anchors.left: thumbnailContentArea.left
            anchors.top: thumbnailContentArea.top
            anchors.margins: Kirigami.Units.smallSpacing
            
            // Dynamic Sizing Logic
            readonly property int maxOverlayWidth: thumbnailContentArea.width - (closeButtonOverlay.visible ? closeButtonOverlay.width : 0) - Kirigami.Units.largeSpacing
            
            // Padding Constants
            readonly property int hPadding: Kirigami.Units.largeSpacing
            readonly property int vPadding: Kirigami.Units.smallSpacing
            
            readonly property bool hasText: titleOverlayLabel.text.length > 0
            readonly property int badgeExtent: speakerBadge.visible ? speakerBadge.width + (hasText ? Kirigami.Units.smallSpacing : 0) : 0

            // Calculate width based on text content + padding, capped at max
            width: Math.min(badgeExtent + (hasText ? titleOverlayLabel.implicitWidth : 0) + hPadding * 2, maxOverlayWidth)
            height: Math.max(titleOverlayLabel.implicitHeight, speakerBadge.visible ? speakerBadge.height : 0) + vPadding * 2
            
            // Background Layer (Blurred Edges)
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.45) 
                radius: Kirigami.Units.smallSpacing
                
                layer.enabled: true
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blurMax: 8
                    blur: 0.5 
                }
            }
            
            // Speaker badge: this window is the one playing. Click mutes its
            // streams, the wheel changes their volume.
            Kirigami.Icon {
                id: speakerBadge
                visible: root.windowPlaying || root.windowMuted
                anchors.left: parent.left
                anchors.leftMargin: parent.hPadding
                anchors.verticalCenter: parent.verticalCenter
                width: Kirigami.Units.iconSizes.small
                height: width
                source: root.windowMuted ? "audio-volume-muted" : "audio-volume-high"
                color: "white"
                isMask: true
                opacity: badgeMouse.containsMouse ? 1 : 0.85

                MouseArea {
                    id: badgeMouse
                    anchors.fill: parent
                    anchors.margins: -Kirigami.Units.smallSpacing
                    hoverEnabled: true
                    onClicked: root.mediaRegistry.toggleMuted(root.windowStreams)
                    onWheel: wheel => {
                        const steps = Math.round((wheel.inverted ? -wheel.angleDelta.y : wheel.angleDelta.y) / 120);
                        if (steps !== 0) {
                            root.mediaRegistry.adjustVolume(root.windowStreams, steps);
                        }
                        wheel.accepted = true;
                    }
                }

                PlasmaComponents3.ToolTip.text: root.windowMuted ? Wrappers.i18n("Unmute") : Wrappers.i18n("Mute")
                PlasmaComponents3.ToolTip.visible: badgeMouse.containsMouse
                PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay
            }

            // Text Layer
            PlasmaComponents3.Label {
                id: titleOverlayLabel
                anchors.left: parent.left
                anchors.leftMargin: parent.hPadding + parent.badgeExtent
                anchors.verticalCenter: parent.verticalCenter
                // Ensure text wraps/elides within the container minus padding
                width: parent.width - parent.hPadding * 2 - parent.badgeExtent
                visible: parent.hasText
                
                text: {
                    if (root.titleIncludesTrack) return ""; 

                    let titleText = root.title;
                    
                    // Strip shortcuts like "{Meta+1}"
                    // Regex: Space (optional) + { + anything + } + End
                    titleText = titleText.replace(/\s*\{[^\}]*\}\s*$/, "");
                    
                    // Check redundancy
                    let appName = root.calculatedAppName;
                    if (appName && titleText.toLowerCase() === appName.toLowerCase()) {
                        return ""; // Hide if redundant
                    }
                    
                    if (!titleText && root.display !== appName) {
                          // Fallback to display only if it's not also redundant
                          titleText = root.display;
                          if (titleText && titleText.toLowerCase() === appName.toLowerCase()) return "";
                    }

                    return titleText || ""; 
                }
                
                elide: Text.ElideRight
                color: "white" 
                font.bold: false
                opacity: 0.85 
            }
        }

        // Close Button Overlay (Top-Right)
        PlasmaComponents3.ToolButton {
            id: closeButtonOverlay
            z: 2003
            visible: root.useOverlayStyle && root.isWin
            
            anchors.right: thumbnailContentArea.right
            anchors.top: thumbnailContentArea.top
            anchors.margins: Kirigami.Units.smallSpacing
            
            icon.name: "window-close"
            display: PlasmaComponents3.AbstractButton.IconOnly
            
            width: height
            height: titleOverlayContainer.height

            background: Item {
                Rectangle {
                    anchors.fill: parent
                    color: Qt.rgba(0, 0, 0, 0.45)
                    radius: Kirigami.Units.smallSpacing
                }
                
                PlasmaExtras.Highlight {
                    anchors.fill: parent
                    visible: closeButtonOverlay.hovered
                    opacity: 0.8
                    hovered: true
                    pressed: closeButtonOverlay.pressed
                }
            }

            onClicked: {
                if (root.parentTask && root.parentTask.tasksRoot) {
                    root.parentTask.tasksRoot.cancelHighlightWindows();
                }
                root.tasksModel.requestClose(root.submodelIndex);
            }
        }
    }

    // UNDER-THUMBNAIL MEDIA BAR
    Loader {
        id: mediaBarLoader
        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.smallSpacing
        // A small gap below, so a hovered button's frame isn't cut off by
        // the tooltip's edge.
        Layout.bottomMargin: Math.round(Kirigami.Units.smallSpacing / 2)

        active: root.showThumbnails && root.config.mediaControlsLocation === 1 && root.showOwnControls
        visible: active

        sourceComponent: ToolTipMediaBar {
            mediaController: root.mediaController

            onActivateRequested: {
                root.tasksModel.requestActivate(root.submodelIndex);
                if (root.parentTask) {
                    root.parentTask.closeTooltip();
                }
            }
        }
    }

    // More than one stream playing from this window's process: list them.
    ToolTipStreamListLoader {
        Layout.fillWidth: true
        Layout.preferredWidth: 0
        Layout.leftMargin: Kirigami.Units.smallSpacing
        Layout.rightMargin: Kirigami.Units.smallSpacing
        mediaRegistry: root.mediaRegistry
        streams: root.showOwnControls && root.mediaController ? root.mediaController.audioStreams : []
        hasPlayer: !!root.playerData
        playerPlaying: !!root.playerData && root.playerData.playbackStatus === Mpris.PlaybackStatus.Playing
        onStreamActivated: {
            if (root.parentTask) {
                root.parentTask.closeTooltip();
            }
        }
    }
}

    // Letter Jump on a group: this window's letter, in the corner.
    Loader {
        id: windowHint
        readonly property var tasksRoot: root.parentTask ? root.parentTask.tasksRoot : null
        readonly property string hint: tasksRoot && tasksRoot.groupHintMode && tasksRoot.groupHintTask === root.parentTask
            ? tasksRoot.groupHintLabel(root.index) : ""
        active: hint !== ""
        z: 1000
        // On a thumbnail in its middle and larger; in a list, by the title.
        x: root.showThumbnails ? Math.round((root.width - width) / 2) : Kirigami.Units.smallSpacing
        y: root.showThumbnails ? Math.round((root.height - height) / 2) : Kirigami.Units.smallSpacing
        sourceComponent: Badge {
            height: Math.round(Kirigami.Units.gridUnit * (root.showThumbnails ? 2 : 1.1))
            colorMode: 4
            // Shown only with a number; the letter replaces it.
            number: root.index + 1
            textOverride: windowHint.hint
        }
    }
}
