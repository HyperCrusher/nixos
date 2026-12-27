set -euo pipefail

declare -A seen
queue=(flake.nix hosts/*/default.nix)

while ((${#queue[@]})); do
  file="${queue[0]}"
  queue=("${queue[@]:1}")

  [[ -d "$file" ]] && file="$file/default.nix"
  [[ "$file" == *.nix && -f "$file" && -z "${seen[$file]:-}" ]] || continue
  seen[$file]=1

  while read -r path; do
    queue+=("$(realpath -m --relative-to=. "$(dirname "$file")/$path")")
  done < <(grep -oE '\.\.?/[[:alnum:]_./-]+' "$file")
done

failed=0
while read -r file; do
  if [[ -z "${seen[$file]:-}" ]]; then
    echo "$file is not imported anywhere"
    failed=1
  fi
done < <(find . -name '*.nix' -printf '%P\n' | sort)

exit $failed
