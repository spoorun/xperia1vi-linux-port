// SPDX-FileCopyrightText: 2026 Störm
// SPDX-License-Identifier: GPL-2.0-or-later
//
// PatternPadTest.qml: a test window for PatternPad.qml, run with
// /usr/lib/qt6/bin/qml PatternPadTest.qml from the folder holding both files.
// It shows the digits a pattern gives, so draw test patterns only, never the
// one you will use. It touches nothing on the system.
//
// Written 30 November 2026 by Störm, assisted by Claude Opus 5.5 (claude.ai),
// for the Xperia 1 VI port (pdx245), Batch IV item 1.

import QtQuick
import QtQuick.Window

Window {
    id: win
    visible: true
    width: 420
    height: 640
    color: "#202326"
    title: "Pattern pad test"

    readonly property string idleText: "Draw at least 6 dots"

    Text {
        id: info
        anchors.top: parent.top
        anchors.topMargin: 32
        anchors.horizontalCenter: parent.horizontalCenter
        color: "white"
        font.pixelSize: 22
        text: win.idleText
    }

    PatternPad {
        id: pad
        anchors.centerIn: parent
        width: Math.min(win.width, win.height) * 0.85
        height: width
        minLength: 6

        onDotAdded: (digit) => info.text = pad.digits.length + " dots"
        onFinished: (digits) => {
            info.text = "Done, " + digits.length + " dots: " + digits;
            console.log("pattern finished, " + digits.length + " dots");
            resetTimer.restart();
        }
        onTooShort: (length) => {
            info.text = "Too short (" + length + "), at least 6";
            resetTimer.restart();
        }
    }

    Timer {
        id: resetTimer
        interval: 3000
        onTriggered: {
            pad.reset();
            info.text = win.idleText;
        }
    }
}
