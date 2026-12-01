/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>
    SPDX-FileCopyrightText: 2024 Fushan Wen <qydwhotmail@gmail.com>
    SPDX-FileCopyrightText: 2024 ivan tkachenko <me@ratijas.tk>
    SPDX-FileCopyrightText: 2022-2023 Alexandra <alexankitty@gmail.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami

// Notification count: a circle that widens into a pill for longer numbers,
// or a plain dot when showNumber is off. Height is set from outside.
Rectangle {
    id: badgeRect

    property int number: 0
    // Shown instead of the number when set (a key name, say).
    property string textOverride: ""
    property bool isUrgent: false
    property bool showNumber: true
    // Above this the count is shortened ("1.2k"); 0 shows it in full.
    property int maxNumber: 999

    // 0 = Theme background, 1 = Fixed red, 2 = System accent, 3 = Custom color,
    // 4 = Inverted (the theme's text color, for the Meta+number hints)
    property int colorMode: 0
    property color customColor: "transparent"
    readonly property bool highlightMode: colorMode !== 0 || isUrgent

    width: showNumber ? Math.max(height, Math.round(label.contentWidth + height * 0.5)) : height
    radius: height / 2
    antialiasing: true
    visible: number > 0

    color: {
        if (isUrgent || colorMode === 1) return Kirigami.Theme.negativeTextColor;
        if (colorMode === 2) return Kirigami.Theme.highlightColor;
        if (colorMode === 3) return badgeRect.customColor;
        if (colorMode === 4) return Kirigami.Theme.textColor;
        return showNumber ? Kirigami.Theme.backgroundColor : Kirigami.Theme.highlightColor;
    }
    // A thin highlight ring only on the theme-colored badge, to set it off the icon.
    // The inverted one gets a ring in the background color, to set it off a
    // light icon.
    border.color: colorMode === 4 ? Kirigami.Theme.backgroundColor
        : (colorMode === 0 && !isUrgent && showNumber) ? Kirigami.Theme.highlightColor : "transparent"
    border.width: 1
    opacity: highlightMode ? 1.0 : 0.85

    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }
    Behavior on width { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }

    // Text centers its line box, ascent and descent included, so digits sit
    // high; center the drawn glyphs instead.
    TextMetrics {
        id: textMetrics
        font: label.font
        text: label.text
    }

    Text {
        id: label
        readonly property rect glyphs: textMetrics.tightBoundingRect
        // At a fractional scale a logical pixel isn't a device one: a glyph
        // put between device pixels is drawn a pixel off one way or the
        // other. So it's snapped to the window's device pixels, from where
        // the badge is (taken once laid out; if the badge moves later, it's
        // at worst as off as without the snap).
        readonly property real dpr: Screen.devicePixelRatio
        property point origin: Qt.point(0, 0)
        function snap(value: real, offset: real): real {
            return Math.round((offset + value) * dpr) / dpr - offset;
        }
        x: snap((badgeRect.width - glyphs.width) / 2 - glyphs.x, origin.x)
        y: snap((badgeRect.height - glyphs.height) / 2 - glyphs.y - baselineOffset, origin.y)
        Component.onCompleted: Qt.callLater(() => label.origin = badgeRect.mapToItem(null, 0, 0))
        visible: badgeRect.showNumber
        font.pixelSize: Math.max(1, Math.round(parent.height * 0.7))
        renderType: Text.QtRendering
        color: badgeRect.colorMode === 4 ? Kirigami.Theme.backgroundColor
            : badgeRect.highlightMode ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
        text: {
            if (badgeRect.textOverride !== "")
                return badgeRect.textOverride;
            const n = badgeRect.number;
            if (badgeRect.maxNumber > 0 && n > badgeRect.maxNumber && n >= 1000) {
                // Floor, not round: 9999 must not read "10k".
                return n < 10000 ? (Math.floor(n / 100) / 10).toLocaleString(Qt.locale(), 'f', n % 1000 < 100 ? 0 : 1) + "k"
                                 : Math.floor(n / 1000) + "k";
            }
            return n.toLocaleString(Qt.locale(), 'f', 0);
        }
    }
}
