/*
    SPDX-FileCopyrightText: 2026 Vitaliy Elin <daydve@smbit.pro>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library

// The tab a section link asked for (SectionLink.tab), taken by the next
// tabbed page that opens (ConfigTabbedPage). Stale after a few seconds, in
// case the dialog didn't switch (unsaved changes, cancelled).
var tab = -1;
var stamp = 0;

function request(index) {
    tab = index;
    stamp = Date.now();
}

function take() {
    const index = Date.now() - stamp < 5000 ? tab : -1;
    tab = -1;
    return index;
}
