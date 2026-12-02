/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A row of separate parts (checkboxes, cards, a label with its field) that
// go on to the next line when the row is too narrow for all of them.
Item {
    id: wrapRow

    default property alias parts: flow.data
    property alias spacing: flow.spacing

    // As wide as all its parts in one line; it may narrow down to its
    // widest part, and then the parts wrap. (A Flow's own implicit width
    // can't be set, hence the Item.)
    implicitWidth: {
        let line = 0, shown = 0;
        for (const part of flow.children) {
            if (part.visible) {
                line += part.implicitWidth;
                shown++;
            }
        }
        return line + Math.max(0, shown - 1) * flow.spacing;
    }
    Layout.minimumWidth: {
        let widest = 0;
        for (const part of flow.children) {
            if (part.visible)
                widest = Math.max(widest, part.implicitWidth);
        }
        return widest;
    }
    implicitHeight: flow.implicitHeight
    Layout.fillWidth: true

    Flow {
        id: flow
        width: wrapRow.width
        spacing: Kirigami.Units.largeSpacing
        // The tallest part's height: a label is centered on it, as in a
        // row layout, not stuck to the top of a taller field.
        readonly property real partHeight: {
            let tallest = 0;
            for (const part of flow.children)
                tallest = Math.max(tallest, part.implicitHeight);
            return tallest;
        }
        // A part wider than the row (a long combo box) is narrowed to it.
        onChildrenChanged: {
            for (const part of flow.children) {
                part.width = Qt.binding(() => Math.min(part.implicitWidth, flow.width));
                if (part instanceof Text) {
                    part.height = Qt.binding(() => flow.partHeight);
                    part.verticalAlignment = Text.AlignVCenter;
                }
            }
        }
    }
}
