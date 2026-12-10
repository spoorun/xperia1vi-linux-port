#!/usr/bin/env python3
# pdx245-camref.py - read, on the laptop, what cerro's Android camera tool
# saved (Sony Xperia 1 VI, pdx245), and sort the Camera app's pictures by
# scene.
#
# Why: the camera reference set of the Android run. The tool
# (tools/cerro-camera-reference in ycrrongos/SM8650-mainline_linux-cerro,
# Apache-2.0) saves, for each launch, a folder camera-ID-TAG-MILLIS holding
# inventory.json (every camera's properties), capture-result.json (what
# Sony's software reported for that shot), a JPEG and, on request, a raw
# frame. This prints the named values we tune against and leaves the rest
# alone.
#
# Needs: python3 only. It runs on the laptop, on files already fetched with
# adb pull. It never talks to the phone.
#
#   python3 pdx245-camref.py cameras DIR
#       the newest inventory.json under DIR: one block per camera id
#   python3 pdx245-camref.py shots DIR
#       one block per shot folder under DIR: files and reported values
#   python3 pdx245-camref.py index DIR DCIM [CSV]
#       give each picture under DCIM (the Camera app's) the scene of the
#       next tool shot taken after it, by time; print the counts; with CSV,
#       write the list there
#
# What it changes: nothing, except the CSV file if one is named.
#
# What it prints: named values only (sizes, levels, matrices, exposure,
# gains, lens position). No serial, place or date is among them. The
# pictures' own names and times are printed by "index" only.
#
# SPDX-License-Identifier: GPL-3.0-or-later

import json
import os
import re
import signal
import sys
import time

FACING = {0: "front", 1: "back", 2: "external"}
LEVEL = {0: "limited", 1: "full", 2: "legacy", 3: "level 3", 4: "external"}
CFA = {0: "RGGB", 1: "GRBG", 2: "GBRG", 3: "BGGR", 4: "RGB", 5: "mono",
       6: "NIR"}
CAPS = {0: "backward-compatible", 1: "manual-sensor",
        2: "manual-post-processing", 3: "raw", 4: "private-reprocessing",
        5: "read-sensor-settings", 6: "burst", 7: "yuv-reprocessing",
        8: "depth", 9: "high-speed-video", 10: "motion-tracking",
        11: "logical-multi-camera", 12: "monochrome", 13: "secure-image",
        14: "system-camera", 15: "offline-processing",
        16: "ultra-high-resolution", 17: "remosaic-reprocessing",
        18: "ten-bit", 19: "stream-use-case", 20: "colour-space-profiles"}
ILLUMINANT = {1: "daylight", 2: "fluorescent", 3: "tungsten",
              17: "standard A", 20: "D55", 21: "D65", 22: "D75", 23: "D50"}
# ImageFormat numbers: RAW_SENSOR 32, RAW_PRIVATE 36, RAW10 37, RAW12 38,
# JPEG 256.
FORMATS = (("32", "raw16"), ("37", "raw10"), ("38", "raw12"),
           ("36", "raw private"), ("256", "jpeg"))

CAMERA_KEYS = (
    "android.lens.info.availableFocalLengths",
    "android.lens.info.availableApertures",
    "android.lens.info.minimumFocusDistance",
    "android.lens.info.hyperfocalDistance",
    "android.lens.info.focusDistanceCalibration",
    "android.lens.info.availableOpticalStabilization",
    "android.lens.info.shadingMapSize",
    "android.sensor.orientation",
    "android.sensor.info.physicalSize",
    "android.sensor.info.pixelArraySize",
    "android.sensor.info.activeArraySize",
    "android.sensor.info.preCorrectionActiveArraySize",
    "android.sensor.info.binningFactor",
    "android.sensor.info.whiteLevel",
    "android.sensor.blackLevelPattern",
    "android.sensor.opticalBlackRegions",
    "android.sensor.info.sensitivityRange",
    "android.sensor.maxAnalogSensitivity",
    "android.sensor.info.exposureTimeRange",
    "android.sensor.info.maxFrameDuration",
    "android.sensor.info.lensShadingApplied",
    "android.control.zoomRatioRange",
    "android.scaler.availableMaxDigitalZoom",
    "android.statistics.info.availableLensShadingMapModes",
    "android.sensor.calibrationTransform1",
    "android.sensor.calibrationTransform2",
    "android.sensor.colorTransform1",
    "android.sensor.colorTransform2",
    "android.sensor.forwardMatrix1",
    "android.sensor.forwardMatrix2",
    "android.lens.intrinsicCalibration",
    "android.lens.distortion",
)

SHOT_KEYS = (
    "android.logicalMultiCamera.activePhysicalId",
    "android.control.zoomRatio",
    "android.sensor.exposureTime",
    "android.sensor.sensitivity",
    "android.control.postRawSensitivityBoost",
    "android.sensor.frameDuration",
    "android.lens.focalLength",
    "android.lens.aperture",
    "android.lens.focusDistance",
    "android.lens.focusRange",
    "android.lens.state",
    "android.control.aeState",
    "android.control.afState",
    "android.control.awbState",
    "android.colorCorrection.gains",
    "android.colorCorrection.transform",
    "android.sensor.neutralColorPoint",
    "android.sensor.dynamicBlackLevel",
    "android.sensor.dynamicWhiteLevel",
    "android.sensor.greenSplit",
    "android.sensor.noiseProfile",
    "android.scaler.cropRegion",
    "android.shading.mode",
    "android.statistics.lensShadingMapMode",
)
SHADING_KEY = "android.statistics.lensShadingCorrectionMap"

FOLDER = re.compile(r"^camera-([^-]+)-(?:(.+)-)?(\d{10,})$")
PICTURES = (".jpg", ".jpeg", ".dng", ".arw", ".heic", ".heif")


def die(text):
    sys.stderr.write(text + "\n")
    sys.exit(2)


def short(value, width=150):
    if isinstance(value, str):
        text = value
    else:
        text = json.dumps(value, separators=(",", ":"))
    if len(text) > width:
        text = text[:width] + " ... (" + str(len(text)) + " characters)"
    return text


def load(path):
    try:
        with open(path, "r", encoding="utf-8") as handle:
            return json.load(handle)
    except (OSError, ValueError) as error:
        print("  cannot read " + os.path.basename(path) + ": " +
              error.__class__.__name__)
        return None


def folders(top):
    """The tool's shot folders under top, oldest first."""
    found = []
    for where, names, _files in os.walk(top):
        for name in names:
            match = FOLDER.match(name)
            if match:
                found.append((int(match.group(3)), match.group(1),
                              match.group(2) or "", os.path.join(where, name)))
    found.sort()
    return found


def names(numbers, table):
    if not isinstance(numbers, list):
        numbers = [numbers]
    return ", ".join(table.get(n, str(n)) for n in numbers)


def largest(sizes):
    best, area = None, -1
    for size in sizes if isinstance(sizes, list) else []:
        match = re.match(r"^(\d+)x(\d+)$", str(size))
        if match and int(match.group(1)) * int(match.group(2)) > area:
            area = int(match.group(1)) * int(match.group(2))
            best = str(size)
    return best


def cameras(top):
    shots = [f for f in folders(top)
             if os.path.isfile(os.path.join(f[3], "inventory.json"))]
    if not shots:
        die("No inventory.json under " + top)
    path = os.path.join(shots[-1][3], "inventory.json")
    data = load(path)
    if not isinstance(data, dict):
        die("inventory.json is not readable")
    entries = data.get("cameras", [])
    print("inventory: " + str(len(entries)) + " camera ids, from folder " +
          os.path.basename(shots[-1][3]))
    for entry in entries:
        keys = entry.get("characteristics", {})
        print("== camera id " + str(entry.get("id")))
        print("  facing: " + names(keys.get("android.lens.facing", "?"),
                                   FACING))
        print("  level: " + names(
            keys.get("android.info.supportedHardwareLevel", "?"), LEVEL))
        print("  can: " + names(
            keys.get("android.request.availableCapabilities", []), CAPS))
        print("  physical ids: " + short(entry.get("physicalIds", [])))
        print("  colour filter: " + names(
            keys.get("android.sensor.info.colorFilterArrangement", "?"), CFA))
        for which in ("1", "2"):
            value = keys.get("android.sensor.referenceIlluminant" + which)
            if value is not None:
                print("  reference light " + which + ": " +
                      names(value, ILLUMINANT))
        sizes = entry.get("outputSizes", {})
        for number, label in FORMATS:
            if number in sizes:
                print("  " + label + ": " + str(len(sizes[number])) +
                      " sizes, largest " + str(largest(sizes[number])) +
                      "; all: " + short(sizes[number], 110))
        for key in CAMERA_KEYS:
            if key in keys:
                print("  " + key[len("android."):] + ": " + short(keys[key]))
        print("  keys reported: " + str(len(keys)))
    return 0


def shading(text):
    """Rows and columns of a lens shading map as Android prints it."""
    if not isinstance(text, str) or "R:(" not in text:
        return None
    red = text.split("R:(", 1)[1].split(")", 1)[0]
    rows = re.findall(r"\[([^\]]*)\]", red)
    if not rows:
        return None
    return len(rows), len(rows[0].split(","))


def shots(top):
    found = folders(top)
    if not found:
        die("No shot folders under " + top)
    print(str(len(found)) + " shot folders")
    for millis, camera, tag, path in found:
        when = time.strftime("%H:%M:%S", time.localtime(millis / 1000))
        print("== " + when + " camera " + camera + " tag " + (tag or "-"))
        files = []
        for name in sorted(os.listdir(path)):
            full = os.path.join(path, name)
            if os.path.isfile(full):
                files.append(name + " " + str(os.path.getsize(full)))
        print("  files: " + "; ".join(files))
        error = os.path.join(path, "error.txt")
        if os.path.isfile(error):
            with open(error, "r", encoding="utf-8", errors="replace") as h:
                print("  error: " + short(h.read().strip(), 200))
        layout = os.path.join(path, "raw-layout.json")
        if os.path.isfile(layout):
            data = load(layout)
            if data is not None:
                print("  raw layout: " + short(data))
        result = os.path.join(path, "capture-result.json")
        if not os.path.isfile(result):
            print("  no capture-result.json")
            continue
        data = load(result)
        if not isinstance(data, dict):
            continue
        for key in SHOT_KEYS:
            if key in data:
                print("  " + key[len("android."):] + ": " +
                      short(data[key], 130))
        size = shading(data.get(SHADING_KEY))
        if size:
            print("  lens shading map: " + str(size[0]) + " rows x " +
                  str(size[1]) + " columns")
        else:
            print("  lens shading map: none")
        print("  keys reported: " + str(len(data)))
    return 0


def index(top, dcim, csv_path):
    found = [f for f in folders(top) if f[2]]
    if not found:
        die("No tagged shot folders under " + top)
    # One mark per scene run: the time of its first tool shot. A tag is
    # SCENE-LENS; the front camera's runs are kept apart from the rear's.
    marks = []
    for millis, _camera, tag, _path in found:
        scene = tag.split("-")[0]
        if tag.endswith("-front"):
            scene += "-front"
        if not marks or marks[-1][1] != scene:
            marks.append((millis / 1000.0, scene))
    pictures = []
    for where, _names, files in os.walk(dcim):
        for name in files:
            if name.lower().endswith(PICTURES):
                full = os.path.join(where, name)
                pictures.append((os.path.getmtime(full), name,
                                 os.path.getsize(full)))
    pictures.sort()
    if not pictures:
        die("No pictures under " + dcim)
    rows, counts, order = [], {}, {}
    for stamp, name, size in pictures:
        scene = "after-last"
        for mark, label in marks:
            if stamp <= mark:
                scene = label
                break
        kind = name.rsplit(".", 1)[-1].lower()
        counts[(scene, kind)] = counts.get((scene, kind), 0) + 1
        order[(scene, kind)] = order.get((scene, kind), 0) + 1
        rows.append((scene, order[(scene, kind)], kind, name, size,
                     time.strftime("%H:%M:%S", time.localtime(stamp))))
    print(str(len(pictures)) + " pictures, " + str(len(marks)) +
          " scene runs")
    for (scene, kind), count in sorted(counts.items()):
        print("  " + scene + " " + kind + ": " + str(count))
    if csv_path:
        with open(csv_path, "w", encoding="utf-8") as handle:
            handle.write("scene,number,type,file,bytes,time\n")
            for row in rows:
                handle.write(",".join(str(item) for item in row) + "\n")
        print("list written: " + csv_path + " (" + str(len(rows)) + " rows)")
    return 0


def main(argv):
    # So that "| head" ends the output quietly.
    signal.signal(signal.SIGPIPE, signal.SIG_DFL)
    if len(argv) == 3 and argv[1] == "cameras":
        return cameras(argv[2])
    if len(argv) == 3 and argv[1] == "shots":
        return shots(argv[2])
    if len(argv) in (4, 5) and argv[1] == "index":
        return index(argv[2], argv[3], argv[4] if len(argv) == 5 else None)
    die("usage: pdx245-camref.py cameras DIR | shots DIR | "
        "index DIR DCIM [CSV]")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
