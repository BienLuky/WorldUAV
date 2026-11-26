#!/usr/bin/env bash
# Restore a collection with one argument; pack one group with two arguments.
set -euo pipefail

usage() {
  printf '%s\n' \
    'Restore all image archives: bash scripts/pack_worlduav_group.sh image' \
    'Restore all video archives: bash scripts/pack_worlduav_group.sh video' \
    'Pack one group (maintainers): bash scripts/pack_worlduav_group.sh image <001|val|test|metadata>' \
    '                             bash scripts/pack_worlduav_group.sh video <001>' \
    'Set WORLDUAV_OUTPUT to use a custom archive/dataset directory.'
}
if [[ $# -lt 1 || $# -gt 2 ]]; then usage >&2; exit 2; fi
kind="$1"
case "$kind" in
  image) collection=WorldUAV_Image ;;
  video) collection=WorldUAV_Video ;;
  *) usage >&2; exit 2 ;;
esac

# One argument restores all ZIP groups directly into the WorldUAV directory.
if [[ $# -eq 1 ]]; then
  command -v unzip >/dev/null || { printf 'Please install unzip.\n' >&2; exit 1; }
  if [[ -n "${WORLDUAV_OUTPUT:-}" ]]; then
    dataset_root="$WORLDUAV_OUTPUT"
  else
    script_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
    dataset_root=''
    for candidate in "$PWD/WorldUAV" "$PWD" "$script_root/WorldUAV" "$script_root" /data/personal/nus-lxw/WorldUAV; do
      if [[ -d "$candidate/$collection" ]]; then
        dataset_root="$candidate"
        break
      fi
    done
  fi
  if [[ -z "$dataset_root" || ! -d "$dataset_root/$collection" ]]; then
    printf 'Dataset directory not found. Download to ./WorldUAV or set WORLDUAV_OUTPUT.\n' >&2
    exit 1
  fi
  dataset_root=$(cd -- "$dataset_root" && pwd)
  shopt -s nullglob
  archives=("$dataset_root/$collection/${collection}_"*.zip)
  if (( ${#archives[@]} == 0 )); then
    printf 'No ZIP archives found in %s/%s\n' "$dataset_root" "$collection" >&2
    exit 1
  fi
  for archive in "${archives[@]}"; do
    printf 'Extracting %s ...\n' "$(basename -- "$archive")"
    # ZIP entries already include WorldUAV_Image/ or WorldUAV_Video/.
    # Re-running restores archived files again, including interrupted extractions.
    unzip -o -q "$archive" -d "$dataset_root"
  done
  printf 'Restored: %s/%s\n' "$dataset_root" "$collection"
  exit 0
fi

# Two arguments retain the original single-group packaging interface.
source_root="${WORLDUAV_SOURCE:-/data/personal/nus-lxw/WorldUAV_nozip}"
output_root="${WORLDUAV_OUTPUT:-/data/personal/nus-lxw/WorldUAV}"
group="$2"

case "$kind" in
  image)
    collection=WorldUAV_Image
    case "$group" in
      metadata)
        stem=WorldUAV_Image_metadata
        paths=("$collection/data.yaml")
        ;;
      val|test)
        stem="WorldUAV_Image_$group"
        paths=("$collection/images/$group" "$collection/labels/$group")
        if [[ -d "$source_root/$collection/annotations/$group" ]]; then
          paths+=("$collection/annotations/$group")
        fi
        ;;
      [0-9][0-9][0-9])
        stem="WorldUAV_Image_train_$group"
        paths=("$collection/images/train/$group" "$collection/labels/train/$group" "$collection/annotations/train/$group")
        ;;
      *) usage >&2; exit 2 ;;
    esac
    ;;
  video)
    [[ "$group" =~ ^[0-9]{3}$ ]] || { usage >&2; exit 2; }
    collection=WorldUAV_Video
    stem="WorldUAV_Video_$group"
    paths=("$collection/$group")
    ;;
  *) usage >&2; exit 2 ;;
esac

for command in zip realpath mktemp; do
  command -v "$command" >/dev/null || { printf 'Missing command: %s\n' "$command" >&2; exit 1; }
done
source_root=$(realpath -e "$source_root")
output_root=$(realpath -m "$output_root")
if [[ "$output_root" == "$source_root" || "$output_root" == "$source_root/"* ]]; then
  printf 'Output must be outside the source directory.\n' >&2; exit 1
fi
for path in "${paths[@]}"; do
  [[ -e "$source_root/$path" ]] || { printf 'Source not found: %s\n' "$source_root/$path" >&2; exit 1; }
done
output_dir="$output_root/$collection"
archive="$output_dir/$stem.zip"
if [[ -e "$archive" ]]; then
  printf 'Output already exists; refusing to overwrite: %s\n' "$archive" >&2; exit 1
fi
mkdir -p "$output_dir"
temp_dir=$(mktemp -d "$output_dir/.packing-$stem.XXXXXX")
cleanup() {
  rm -f -- "$temp_dir/$stem.zip"
  rmdir -- "$temp_dir" 2>/dev/null || true
}
trap cleanup EXIT
printf 'Packing %s ...\n' "$stem"
(
  cd "$source_root"
  zip -q -r -1 "$temp_dir/$stem.zip" "${paths[@]}" \
    -x '*.cache' '*/.ms_upload_cache' '*/.DS_Store'
)
# Publish only after ZIP creation completes.
mv -n -- "$temp_dir/$stem.zip" "$archive"
[[ ! -e "$temp_dir/$stem.zip" ]] || { printf 'Output appeared while packing; refusing to overwrite.\n' >&2; exit 1; }
printf 'Ready to upload:\n%s\n' "$archive"
