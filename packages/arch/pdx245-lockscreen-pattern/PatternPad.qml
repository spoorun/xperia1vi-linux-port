// SPDX-FileCopyrightText: 2026 Störm
// SPDX-License-Identifier: GPL-2.0-or-later
//
// PatternPad.qml: a 3 x 3 pattern pad for Plasma Mobile's lock screen.
// The dots are numbered 1 to 9 like the PIN pad (1 top left, 9 bottom right);
// a drawn pattern is handed on as those digits, so the pattern works as the PIN.
// Every dot the finger passes over counts, in the order passed, and a dot may
// count again later (1235785). Staying on a dot, or leaving it and coming
// straight back, counts it once, so the same digit never comes twice in a row.
// A jump straight across a dot (1 to 3, 1 to 9, 2 to 8) always takes in the
// dot between (123, 159, 258), so the digits never depend on drawing speed.
//
// Written 30 November 2026 by Störm, assisted by Claude Opus 5.5 (claude.ai),
// for the Xperia 1 VI port (pdx245), Batch IV item 1 (Workspace doc, "Pattern unlock").
// New code; the idea follows Android's pattern lock and the pattern pad of
// vitovt/KDEPlasmaPatternLock (GPL-3.0-only, commit 4633ff7), which was read
// but not copied. Decided by Störm 30 November 2026: at least 6 dots, trail
// shown (18:42); dots may repeat, and a swipe across dots takes them all in
// (19:15). Version 2, 30 November 2026: repeats allowed; the path between two
// touch readings is followed, so a fast swipe cannot skip a dot.

import QtQuick

Item {
    id: root

    // At least this many dots before the pattern is handed on.
    property int minLength: 6
    // Draw the lines between the chosen dots and to the finger.
    property bool showTrail: true

    property color dotColor: Qt.rgba(1, 1, 1, 0.2)
    property color activeDotColor: Qt.rgba(1, 1, 1, 0.8)
    // A CSS colour string, because the trail is drawn on a Canvas.
    property string trailColor: "rgba(255, 255, 255, 0.6)"

    // Size of a dot, and how near its centre a finger must come to pick it.
    property real dotSize: Math.min(width, height) / 9
    property real hitRadius: Math.min(width, height) / 8

    // The dots chosen so far, as digits.
    readonly property string digits: _digits

    property string _digits: ""
    property real _fingerX: 0
    property real _fingerY: 0
    property bool _tracking: false

    signal dotAdded(int digit)
    signal finished(string digits)
    signal tooShort(int length)

    implicitWidth: 300
    implicitHeight: 300

    Accessible.role: Accessible.Grouping
    Accessible.name: "Pattern pad"

    function reset() {
        _digits = "";
        _tracking = false;
        trail.requestPaint();
    }

    function _cell() {
        return Math.min(width, height) / 3;
    }

    // Centre of dot d (1 to 9).
    function _centre(d) {
        const i = d - 1;
        const c = _cell();
        const ox = (width - c * 3) / 2;
        const oy = (height - c * 3) / 2;
        return Qt.point(ox + (i % 3 + 0.5) * c, oy + (Math.floor(i / 3) + 0.5) * c);
    }

    // The dot under (x, y), or 0.
    function _hit(x, y) {
        for (let d = 1; d <= 9; ++d) {
            const p = _centre(d);
            const dx = x - p.x;
            const dy = y - p.y;
            if (dx * dx + dy * dy <= hitRadius * hitRadius) {
                return d;
            }
        }
        return 0;
    }

    // The last dot taken, or 0.
    function _last() {
        return _digits.length > 0 ? Number(_digits[_digits.length - 1]) : 0;
    }

    function _push(d) {
        _digits += String(d);
        dotAdded(d);
    }

    function _add(d) {
        const last = _last();
        if (d === 0 || d === last) {
            return;
        }
        if (last !== 0) {
            // A dot exactly between the last dot and this one is taken in first.
            const a = last - 1;
            const b = d - 1;
            const ar = Math.floor(a / 3), ac = a % 3;
            const br = Math.floor(b / 3), bc = b % 3;
            if ((ar + br) % 2 === 0 && (ac + bc) % 2 === 0) {
                _push(((ar + br) / 2) * 3 + (ac + bc) / 2 + 1);
            }
        }
        _push(d);
    }

    // Follow the finger from (x0, y0) to (x1, y1) in small steps, so that every
    // dot on the way counts even when the touch readings are far apart.
    function _trace(x0, y0, x1, y1) {
        const dx = x1 - x0;
        const dy = y1 - y0;
        const n = Math.max(1, Math.ceil(Math.sqrt(dx * dx + dy * dy) / Math.max(1, hitRadius / 3)));
        for (let i = 1; i <= n; ++i) {
            _add(_hit(x0 + dx * i / n, y0 + dy * i / n));
        }
    }

    Canvas {
        id: trail
        anchors.fill: parent
        visible: root.showTrail

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (root._digits.length === 0) {
                return;
            }
            ctx.strokeStyle = root.trailColor;
            ctx.lineWidth = Math.max(2, root.dotSize / 6);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            for (let i = 0; i < root._digits.length; ++i) {
                const p = root._centre(Number(root._digits[i]));
                if (i === 0) {
                    ctx.moveTo(p.x, p.y);
                } else {
                    ctx.lineTo(p.x, p.y);
                }
            }
            if (root._tracking) {
                ctx.lineTo(root._fingerX, root._fingerY);
            }
            ctx.stroke();
        }
    }

    Repeater {
        model: 9

        delegate: Rectangle {
            required property int index
            readonly property int digit: index + 1
            readonly property bool active: root.showTrail && root._digits.indexOf(String(digit)) !== -1
            readonly property point centre: root._centre(digit)

            width: active ? root.dotSize * 1.3 : root.dotSize
            height: width
            radius: width / 2
            x: centre.x - width / 2
            y: centre.y - height / 2
            color: active ? root.activeDotColor : root.dotColor

            Behavior on width {
                NumberAnimation { duration: 100 }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        // Keep the lock screen's flickable from taking the drag.
        preventStealing: true

        onPressed: (mouse) => {
            root.reset();
            root._tracking = true;
            root._fingerX = mouse.x;
            root._fingerY = mouse.y;
            root._add(root._hit(mouse.x, mouse.y));
            trail.requestPaint();
        }

        onPositionChanged: (mouse) => {
            if (!root._tracking) {
                return;
            }
            root._trace(root._fingerX, root._fingerY, mouse.x, mouse.y);
            root._fingerX = mouse.x;
            root._fingerY = mouse.y;
            trail.requestPaint();
        }

        onReleased: {
            root._tracking = false;
            trail.requestPaint();
            const n = root._digits.length;
            if (n >= root.minLength) {
                root.finished(root._digits);
            } else if (n > 0) {
                root.tooShort(n);
            }
        }

        onCanceled: root.reset()
    }
}
