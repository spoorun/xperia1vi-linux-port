#!/bin/bash
# pdx245-ssc-make-set.sh - build the sensor file set for hexagonrpcd.
# Run on the laptop, not as root. Reads the two source folders; writes only
# the output folder, the archive and the file list.
#   usage: pdx245-ssc-make-set.sh <vendor etc/sensors> <persist sensors> <out dir> <list file>
set -euo pipefail
[ $# -eq 4 ] || { echo "usage: $0 <vendor etc/sensors> <persist sensors> <out dir> <list file>" >&2; exit 2; }
vendor=$1 persist=$2 out=$3 list=$4
reg=$persist/registry

for p in "$vendor/config/json.lst" "$vendor/sns_reg_config" "$reg/registry" \
         "$reg/sns_reg_version" "$reg/dynamic_config/json.lst" "$reg/parsed_file_list.csv"; do
    [ -e "$p" ] || { echo "missing $p" >&2; exit 1; }
done
[ ! -e "$out" ] || { echo "$out exists; move it away first" >&2; exit 1; }

set_dir=$out/set
mkdir -p "$set_dir/sensors"
cp -r "$vendor/config"           "$set_dir/sensors/config"
cp    "$vendor/sns_reg_config"   "$set_dir/sensors/sns_reg.conf"
cp -r "$reg/registry"            "$set_dir/sensors/registry"
cp    "$reg/sns_reg_version"     "$set_dir/sensors/sns_reg_version"
cp -r "$reg/dynamic_config"      "$set_dir/sensors/dynamic_config"
cp    "$reg/parsed_file_list.csv" "$set_dir/sensors/parsed_file_list.csv"

# The registry's sns_reg_config entry records each config file's time. Set
# those to 0 (Armada's method); nothing else in the registry is changed.
python3 -I - "$set_dir/sensors/registry/sns_reg_config" <<'PY'
import json, sys
path = sys.argv[1]
with open(path) as f:
    entry = json.load(f)
if not isinstance(entry, dict) or len(entry) != 1:
    sys.exit("sns_reg_config: not a single-group registry entry")
group, items = next(iter(entry.items()))
n = 0
for key, item in items.items():
    if isinstance(item, dict) and "data" in item:
        item["data"] = "0"
        n += 1
with open(path, "w") as f:
    json.dump(entry, f, separators=(",", ":"))
print(f"sns_reg_config: {n} recorded times set to 0 (group {group})")
PY

# hexagonrpcd reports real file times to the firmware: make them all 0 too.
find "$set_dir" -exec touch -h -d @0 {} +

( cd "$set_dir" && find . -mindepth 1 | LC_ALL=C sort ) > "$list"
tar --numeric-owner --owner=0 --group=0 -C "$out" -cf "$out/pdx245-ssc-set.tar" set
chmod -R go-rwx "$out"
echo "set:     $set_dir ($(find "$set_dir" -type f | wc -l) files)"
echo "archive: $out/pdx245-ssc-set.tar"
echo "list:    $list (names only)"
