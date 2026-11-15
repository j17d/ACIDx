#!/usr/bin/env bash
# demdat converts GeoTIFF DEMs to .dat files
# this makes the DEM ingestible by xmeshfem3D when building interfaces
# it requires GDAL and awk

set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") --dem <path> --dat <path> --size <width> <height>

  --dem requires a path to a GeoTIFF heightmap
  --dat requires a path to the output .dat file
  --size requires target dimensions (ints) for the output heightmap
EOF
  exit 1
}

# initialize vars
DEM=""
DAT=""
SIZE_W=""
SIZE_H=""

# $# gives us total args, we work down the stack shifting when we match on flags
# we shift by total args in that segment, so --dem + val is 2 hence shift 2
# ditto for size where we shift by 3
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dem) DEM="$2"; shift 2 ;;
    --dat) DAT="$2"; shift 2 ;;
    --size) SIZE_W="$2"; SIZE_H="$3"; shift 3 ;;
    -h|--help) usage ;;
    *) echo "Unknown option $1" >&2; usage ;;
  esac
done

# error out if we didnt correctly pass things in
[[ -z $DEM ]] && { echo "ERROR: --dem is required" >&2; usage; }
[[ -z $DAT ]] && { echo "ERROR: --dat is required" >&2; usage; }
[[ -z $SIZE_W || -z $SIZE_H ]] && { echo "ERROR: --size W H is required" >&2; usage; }
[[ ! -f "$DEM" ]] && { echo "ERROR: Can't find GeoTIFF '$DEM'" >&2; exit 1; }

# regex explained:
# ^[1-9] means start of string should have a positive digit
# [0-9]*$ means match zero or more digits after until end of string
[[ "$SIZE_W" =~ ^[1-9][0-9]*$ ]] || { echo "ERROR: width is a positive integer" >&2; exit 1; }
[[ "$SIZE_H" =~ ^[1-9][0-9]*$ ]] || { echo "ERROR: height is a positive integer" >&2; exit 1; }

# setup a temp working directory
# trap ensures that we tear down the workspace on program exit (for any reason)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# now we reshape the heightmap to fit the dimensions of the SPECFEM model
# this is effectively a no-op if your size equals the dimensions
# we're doing this because often we want to downscale to coarsen the mesh
gdalwarp -q -r average -ts "$SIZE_W" "$SIZE_H" "$DEM" "$WORK/warp.tif"

# and we convert to ESRI Arc ASCII Format
# DECIMAL_PRECISION=10 should be high enough for %g truncation later
# we add FORCE_CELLSIZE=true so that if we have non-square pixels it doesn't scream
gdal_translate -q -of AAIGrid -co DECIMAL_PRECISION=10 -co FORCE_CELLSIZE=TRUE \
  "$WORK/warp.tif" "$WORK/dem.asc"

# we use awk to read the data, check for NODATA, and flip it before writing to STDOUT
awk '
# initialize
BEGIN {
  has_nodata = 0
  nodata = 0
  min_val = 1e38
  row_count = 0
  ncols = 0
  error = 0
}

# parse through the header of the .asc file gdal_translate made
# we can just look for a letter to find these
/^[a-zA-Z]/ {
  kw = tolower($1)
  if (kw == "nodata_value") {
    # coerce into number
    nodata = $2 + 0
    has_nodata = 1
  }
  if (kw == "ncols") {
    ncols = $2 + 0
  }
  next
}

{
  row_count++
  for (i = 1; i <= NF; i++) {
    # coerce value to number
    v = $i + 0
    if (has_nodata && v == nodata) {
      printf "ERROR: NODATA at row %d col %d\n", row_count, i > "/dev/stderr"
      error = 1
      exit 1
    }
    grid[row_count, i] = v
    if (v < min_val) {
      min_val = v
    }
  }
}

# read rows backward, adjust by min_val, write out to STDOUT
END {
  if (error) {
    exit 1
  }
  # moving backward through rows to flip
  for (r = row_count; r >= 1; r--) {
    for (c = 1; c <= ncols; c++) {
      # adjust by min_val so zero is the floor
      printf "%g\n", grid[r,c] - min_val
    }
  }
}
' "$WORK/dem.asc" > "$DAT"
