// SPDX-FileCopyrightText: 2026 Störm
// SPDX-License-Identifier: GPL-2.0-or-later
//
// PatternPad.qml: a 3 x 3 pattern pad for Plasma Mobile's lock screen.
// The dots are numbered 1 to 9 like the PIN pad (1 top left, 9 bottom right);
// a drawn pattern is handed on as those digits, so the pattern works as the PIN.
// Each dot counts once. Drawing straight across an unused dot picks it up
// (1 to 3 gives 123), as on Android, so the digits a pattern gives never depend
// on how fast it was drawn.
//
// Written 30 November 2026 by Claude (Opus 5.5, claude.ai) for Störm's
// Xperia 1 VI port (pdx245), Batch IV item 1 (Workspace doc, "Pattern unlock").
// New code; the idea follows Android's pattern lock and the pattern pad of
// vitovt/KDEPlasmaPatternLock (GPL-3.0-only, commit 4633ff7), which was read
// but not copied. Decided by Störm 30 November 2026: at least 6 dots, trail shown.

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

    function _used(d) {
        return _digits.indexOf(String(d)) !== -1;
    }

    function _push(d) {
        _digits += String(d);
        dotAdded(d);
    }

    function _add(d) {
        if (d === 0 || _used(d)) {
            return;
        }
        if (_digits.length > 0) {
            // A dot exactly between the last dot and this one is picked up first.
            const a = Number(_digits[_digits.length - 1]) - 1;
            const b = d - 1;
            const ar = Math.floor(a / 3), ac = a % 3;
            const br = Math.floor(b / 3), bc = b % 3;
            if ((ar + br) % 2 === 0 && (ac + bc) % 2 === 0) {
                const mid = ((ar + br) / 2) * 3 + (ac + bc) / 2 + 1;
                if (!_used(mid)) {
                    _push(mid);
                }
            }
        }
        _push(d);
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
            root._fingerX = mouse.x;
            root._fingerY = mouse.y;
            root._add(root._hit(mouse.x, mouse.y));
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
