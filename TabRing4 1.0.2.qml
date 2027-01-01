/* =====================================================
 * TAB RING 4
 *
 * Copyright © 2026 yonah_ag
 *
 *  This program is free software; you can redistribute it or modify it under
 *  the terms of the GNU General Public License version 3 as published by the
 *  Free Software Foundation and appearing in the accompanying LICENSE file.
 *
 *  Description
 *  -------------
 *  Enhanced "Let Ring" for solo TAB scores in MuseScore 4
 *
 *  01 Jan  2027 | 1.0.2 | New thumbnail
 *  30 Dec 2026 | 1.0.1 | Create ring notes as invisible
 *  27 Dec 2026 | 1.0.0 | Initial release
 *
 * =====================================================
 */

import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import QtQuick.Window 2.3
import MuseScore 3.0

MuseScore {

    id: tabRing

    menuPath: "Plugins.TAB Ring"
    title: "TAB Ring"
    version: "1.0.2"
    description: "Guitar Let Ring"
    requiresScore: true
    thumbnailName: "TabTools.png"

    property int maxRingTicks: 3840
    property color ringColor: "#A0A0A0"

// =====================================================
// USER INTERFACE
// =====================================================

Window {

    id: configWindow

    title: "TAB Ring"
    width: 240
    height: 114
    visible: false

    SystemPalette {
        id: systemColors
        colorGroup: SystemPalette.Active
    }

    ColumnLayout {

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: statusBar.top
        spacing: 12

        RowLayout {

            Layout.alignment: Qt.AlignHCenter
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            Layout.topMargin: 12
            spacing: 12

            Label { text: "Stave" }

            SpinBox { id: staveSelector
                from: 2
                to: 4
                value: 2
                stepSize: 1
                editable: true
                Layout.preferredWidth: 55
            }

            Label { text: "Voice" }

            SpinBox { id: voiceSelector
                from: 1
                to: 2
                value: 1
                stepSize: 1
                editable: true
                Layout.preferredWidth: 55
            }
        }

        RowLayout {

            Layout.alignment: Qt.AlignHCenter
            spacing: 12

            Button { id:processButton

                Layout.preferredWidth: 96
                text: "Process"
                enabled: true

                onClicked: {

                    var stave = staveSelector.value;
                    var voice = voiceSelector.value;

                    var error = checkRingRange(stave, voice);

                    if (error !== "") {
                        statusLabel.text = error;
                        return;
                    }

                    statusLabel.text = "Processing Stave " + stave + " Voice " + voice;
                    var failed = processTabRing(stave - 1, voice - 1);
                    statusLabel.text = failed > 0  ? "Processing finished. Ties failed: " + failed  : "Processing finished.";
                }
            }

            Button {
                Layout.preferredWidth: 96
                text: "Cancel"
                onClicked: { configWindow.close(); }
            }
        }

        // Flexible space above status bar
        Item {
            Layout.fillHeight: true
        }
    }

    // =====================================================
    // STATUS BAR
    // =====================================================

    Rectangle {

        id: statusBar

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        height: 28

        color: systemColors.window

        Label {

            id: statusLabel

            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10

            text: "Ready"
            color: systemColors.windowText

            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
}


    // =====================================================
    // DETERMINE PROCESSING RANGE
    // =====================================================

    function getRingRange() {

        var cursor = curScore.newCursor();

        var startTick = 0;
        var endTick = curScore.lastSegment.tick + 1;
        var hasSelection = false;

        cursor.rewind(Cursor.SELECTION_START);

        if (cursor.segment) {
            hasSelection = true;
            startTick = cursor.tick;
            cursor.rewind(Cursor.SELECTION_END);
            endTick = (cursor.tick === 0) ? curScore.lastSegment.tick + 1  : cursor.tick;
        }

        return {
            startTick: startTick,
            endTick: endTick,
            hasSelection: hasSelection
        };
    }

    // =====================================================
    // POSITION CURSOR
    // =====================================================

    function positionCursor(cursor, staff, voice, range) {

        cursor.voice = voice;
        cursor.staffIdx = staff;

        if (range.hasSelection) {
            cursor.rewindToTick(range.startTick);
        } else {
            cursor.rewind(Cursor.SCORE_START);
        }
        cursor.voice = voice;
        cursor.staffIdx = staff;
    }

    // =====================================================
    // VALIDATE SELECTED STAVE AND VOICE
    // =====================================================

    function checkRingRange(stave, voice) {

        if (!curScore) {  return "No score is open.";  }
        if (stave < 2 || stave > 4) { return "Stave must be between 2 and 4.";  }
        if (stave > curScore.nstaves) { return "Stave " + stave +  " does not exist in this score."; }
        if (voice < 1 || voice > 2) { return "Voice must be 1 or 2."; }

        var range = getRingRange();

        if (range.endTick <= range.startTick) { return "The selected range is empty.";  }

        var cursor = curScore.newCursor();

        positionCursor(cursor, stave - 1, voice - 1, range);

        var chordFound = false;
        var guitarNoteFound = false;

        while (cursor.segment && cursor.tick < range.endTick)
        {
            var elm = cursor.element;

            if (elm && elm.type === Element.CHORD) {

                chordFound = true;

                for (var ii = 0; ii < elm.notes.length; ii++) {
                    var str = elm.notes[ii].string;
                    if (str >= 0 && str <= 5) {
                        guitarNoteFound = true;
                        break;
                    }
                }
            }

            cursor.next();
        }

        if (!chordFound) {
            return "No chords found in Voice " + voice + " on Stave " + stave +  " within the processing range.";
        }

        if (!guitarNoteFound) { return "No valid guitar-string assignments " + "found in the selected stave and voice.";
        }

        return "";
    }

    // =====================================================
    // PARSE STRING STOP MARKERS
    // =====================================================

    function getRingStops(text) {

        var stopped = {};

        if (!text) {
            return stopped;
        }

        // Remove MuseScore text-formatting tags
        var plainText = String(text)
            .replace(/<[^>]*>/g, "")
            .trim();

        // Match $ followed by string numbers 1 to 6
        var match = plainText.match(/^\$([1-6]+)$/);

        if (!match) {
            return stopped;
        }

        var digits = match[1];

        for (var ii = 0; ii < digits.length; ii++) {

            var stringIndex =
                parseInt(digits.charAt(ii), 10) - 1;

            stopped[stringIndex] = true;
        }

        return stopped;
    }

    // =====================================================
    // MAIN PROCESSING FUNCTION
    // =====================================================

    function processTabRing(targetStaff, targetVoice) {

        console.log("TAB Ring started");

        var activeStrings = {};
        var tiesToCreate = [];

        var protectedNotesCount = 0;
        var notesCreated = 0;
        var stopMarkersFound = 0;
        var stringsStopped = 0;

        var range = getRingRange();

        var startTick = range.startTick;
        var endTick = range.endTick;

        // =====================================================
        // COLLECT STOP MARKERS
        // =====================================================

        var stopEvents = {};
        var markerCursor = curScore.newCursor();

        positionCursor(markerCursor, targetStaff,  targetVoice,  range);

        while (markerCursor.segment && markerCursor.tick < endTick)
        {
            var markerTick = markerCursor.tick;
            var segment = markerCursor.segment;

            var annotations = segment.annotations;

            for (var aa = 0; aa < annotations.length; aa++) {

                var annotation = annotations[aa];

                if (annotation.type !== Element.STAFF_TEXT) { continue; }

                var stopped = getRingStops(annotation.text);
                var validMarker = false;

                for (var key in stopped) {
                    validMarker = true;
                    if (!stopEvents[markerTick]) {
                        stopEvents[markerTick] = {};
                    }
                    stopEvents[markerTick][key] = true;
                }

                if (validMarker) { stopMarkersFound++; }
            }

            markerCursor.next();
        }

        // =====================================================
        // PASS 1: CREATE RINGING NOTES
        // =====================================================

        curScore.startCmd();

        var cursor = curScore.newCursor();

        positionCursor(cursor, targetStaff, targetVoice, range);

        var processedStopTicks = {};

        while (cursor.segment && cursor.tick < endTick)
        {
            var currentTick = cursor.tick;

            // ---------------------------------------------
            // APPLY STRING STOP MARKERS
            // ---------------------------------------------

            if (stopEvents[currentTick] && !processedStopTicks[currentTick])
            {
                var stoppedStrings = stopEvents[currentTick];

                for (var stopKey in stoppedStrings) {
                    if (activeStrings[stopKey]) {
                        delete activeStrings[stopKey];
                        stringsStopped++;
                    }
                }
                processedStopTicks[currentTick] = true;
            }

            var elm = cursor.element;

            // Stop ringing at rests
            if (!elm || elm.type === Element.REST) {
                activeStrings = {};
                cursor.next();
                continue;
            }

            if (elm.type === Element.CHORD) {

                var pluckedStrings = {};
                var protectedStrings = {};

                // ---------------------------------------------
                // EXAMINE EXISTING NOTES
                // ---------------------------------------------

                var originalNoteCount = elm.notes.length;

                for (var ii = 0; ii < originalNoteCount; ii++) {
                    var note = elm.notes[ii];
                    var str = note.string;

                    if (str < 0) { continue; }

                    // Existing tied notes are protected
                    if (note.tieBack || note.tieForward) {
                        protectedStrings[str] = true;
                        protectedNotesCount++;
                        continue;
                    }

                    // Register newly plucked note
                    pluckedStrings[str] = true;

                    activeStrings[str] = {
                        pitch: note.pitch,
                        tpc1: note.tpc1,
                        tpc2: note.tpc2,
                        string: note.string,
                        fret: note.fret,
                        startTick: currentTick,
                        lastNote: note,
                        blocked: false
                    };
                }

                // ---------------------------------------------
                //  PROTECT EXISTING TIED STRINGS
                // ---------------------------------------------

                for (var protectedKey in protectedStrings) {
                    if (activeStrings[protectedKey]) {
                        activeStrings[protectedKey].blocked = true;
                    }
                }

                // ---------------------------------------------
                //  CARRY OVER RINGING NOTES
                // ---------------------------------------------

                for (var sKey in activeStrings) {

                    var strIdx = parseInt(sKey, 10);
                    var ringData = activeStrings[strIdx];

                    // Newly plucked note replaces previous ring
                    if (pluckedStrings[strIdx]) { continue; }

                    var elapsed = currentTick - ringData.startTick;

                    // Maximum ringing duration
                    if (elapsed >= maxRingTicks) {
                        delete activeStrings[strIdx];
                        continue;
                    }

                    // Never modify existing tied notes
                    if (protectedStrings[strIdx]) { continue; }

                    // Do not extend interrupted tie chains
                    if (ringData.blocked) { continue; }

                    // -----------------------------------------
                    //  CHECK WHETHER STRING IS OCCUPIED
                    // -----------------------------------------

                    var stringOccupied = false;

                    for (var ee = 0; ee < elm.notes.length; ee++) {

                        var existingNote = elm.notes[ee];

                        if (existingNote.string === ringData.string) {
                            stringOccupied = true;
                            break;
                        }
                    }

                    if (stringOccupied) { continue; }

                    // -----------------------------------------
                    //  CREATE RINGING NOTE
                    // -----------------------------------------

                    var newNote = newElement(Element.NOTE);

                    newNote.pitch = ringData.pitch;
                    newNote.tpc1 = ringData.tpc1;
                    newNote.tpc2 = ringData.tpc2;
                    newNote.string = ringData.string;
                    newNote.fret = ringData.fret;
                    newNote.color = ringColor;
                    newNote.visible = false;

                    elm.add(newNote);
                    notesCreated++;

                    // Record required tie
                    tiesToCreate.push({

                        fromNote: ringData.lastNote,
                        toNote: newNote,
                        pitch: ringData.pitch,
                        tick: currentTick
                    });

                    // Continue ringing chain
                    ringData.lastNote = newNote;
                }
            }

            cursor.next();
        }

        // Commit newly created notes
        curScore.endCmd();

        console.log("PASS 1 complete");
        console.log("Notes created:", notesCreated);
        console.log("Ties required:", tiesToCreate.length);

        // =====================================================
        // PASS 2: CREATE AND COLOUR TIES
        // =====================================================

        var successCount = 0;
        var failureCount = 0;
        var existingCount = 0;

        curScore.startCmd();

        for (var tt = 0; tt < tiesToCreate.length; tt++) {

            var tieData = tiesToCreate[tt];
            var previousNote = tieData.fromNote;
            var destinationNote = tieData.toNote;

            // ---------------------------------------------
            // CHECK FOR EXISTING TIE
            // ---------------------------------------------

            if (previousNote.tieForward ||
                destinationNote.tieBack) {
                existingCount++;
                continue;
            }

            // ---------------------------------------------
            // SELECT ORIGINATING NOTE
            // ---------------------------------------------

            curScore.selection.clear();

            var selected = curScore.selection.select(previousNote, false);

            if (!selected) {
                console.log("Selection failed:", tieData.pitch, "at tick:", tieData.tick );
                failureCount++;
                continue;
            }

            // ---------------------------------------------
            // CREATE TIE
            // ---------------------------------------------

            cmd("tie");

            if (previousNote.tieForward) {
                previousNote.tieForward.color = ringColor;
                successCount++;
            } else {
                failureCount++;
            }
        }

        curScore.selection.clear();
        curScore.endCmd();

        // =====================================================
        // RESULTS
        // =====================================================

        console.log("TAB Ring");
        console.log("Stave:", targetStaff + 1);
        console.log("Voice:", targetVoice + 1);
        console.log("Notes created:", notesCreated);
        console.log("Ties requested:", tiesToCreate.length);
        console.log("Ties created:", successCount);
        console.log("Existing ties skipped:", existingCount);
        console.log("Existing tied notes protected:", protectedNotesCount);
        console.log("Stop markers found:", stopMarkersFound);
        console.log("Active strings stopped:", stringsStopped);
        console.log("Ties failed:", failureCount);
        return failureCount;
    }

    // =====================================================
    // STARTUP
    // =====================================================

    onRun: {

        if (!curScore) {
            console.log("TAB Ring: No score open");
            statusLabel.text = "No score open";
            processButton.enabled = false;
        } else {
            statusLabel.text = "TAB Ring " + version;
            processButton.enabled = true;
        }

        configWindow.showNormal();
    }
}
