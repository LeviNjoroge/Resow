#!/usr/bin/env bash
# Cuts one map file for each county out of the Protomaps basemap, and writes the list the app reads.
#   build.sh <folder for the files> [address of the basemap]
# Needs go-pmtiles as `pmtiles`. docs/decisions/0007-map.md says where everything comes from.
set -euo pipefail
out=$1
from=${2:-https://s3.us-west-2.amazonaws.com/us-west-2.opendata.source.coop/protomaps/openstreetmap/v4.pmtiles}
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$out"

cut_one() {
  local id
  id=$(basename "$1" .json)
  for try in 1 2 3; do
    if pmtiles extract "$2" "$3/$id.pmtiles" --region="$1" --maxzoom=15 > "$3/$id.log" 2>&1 &&
      pmtiles verify "$3/$id.pmtiles" >> "$3/$id.log" 2>&1; then
      rm "$3/$id.log"
      echo "$id"
      return
    fi
    sleep $((try * 5))
  done
  cat "$3/$id.log" >&2
  return 1
}
export -f cut_one
printf '%s\0' "$here"/regions/*.json | xargs -0 -P 4 -I{} bash -c 'cut_one "$@"' _ {} "$from" "$out"

python3 -I - "$out" "$here/../../assets/maps/counties.json" "$from" <<'PY'
import hashlib, json, pathlib, sys
out, counties, source = pathlib.Path(sys.argv[1]), json.load(open(sys.argv[2])), sys.argv[3]
maps, wrong = {}, []
for county in counties:
    data = (out / f"{county['id']}.pmtiles").read_bytes()
    maps[county['id']] = {'bytes': len(data), 'sha256': hashlib.sha256(data).hexdigest()}
    # The app says how large a download is before it starts, so the two may not drift apart.
    if abs(len(data) / 1e6 - county['mb']) > max(1.5, county['mb'] * 0.15):
        wrong.append(f"{county['id']}: {len(data) / 1e6:.1f} MB, but counties.json says {county['mb']}")
if wrong:
    sys.exit('\n'.join(wrong))
note = f'Cut from {source}. Data © OpenStreetMap contributors, ODbL.'
(out / 'index.json').write_text(json.dumps({'from': note, 'maps': maps}, ensure_ascii=False, indent=1) + '\n')
print(len(maps), 'counties,', round(sum(m['bytes'] for m in maps.values()) / 1e6), 'MB')
PY
