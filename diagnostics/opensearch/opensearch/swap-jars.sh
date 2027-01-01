#!/bin/bash
# swap-jars.sh fetch LIST DIR   download every jar in LIST into DIR and check its sha256
# swap-jars.sh swap LIST DIR    replace the older matching jars under /usr/share/opensearch
set -euo pipefail
shopt -s globstar nullglob

mode=$1 list=$2 jars=$3
total=0

while read -r sha path artifact; do
  case "$sha" in ''|'#'*) continue ;; esac
  new=$(basename "$path")
  want=$(basename "$(dirname "$path")")

  if [ "$mode" = fetch ]; then
    curl -fsSL --retry 3 -o "$jars/$new" "https://repo1.maven.org/maven2/$path"
    echo "$sha  $jars/$new" | sha256sum -c -
    continue
  fi

  # The digit after the artifact name keeps netty-codec from matching netty-codec-http.
  for old in /usr/share/opensearch/**/"$artifact"-[0-9]*.jar; do
    total=$((total + 1))
    have=$(basename "$old" .jar)
    have=${have#"$artifact"-}
    [ "$(printf '%s\n' "$have" "$want" | sort -V | tail -1)" = "$have" ] && continue
    install -o 1000 -g 1000 -m 644 "$jars/$new" "$(dirname "$old")/$new"
    rm -f "$old"
    echo "$old -> $new"
  done
done < "$list"

if [ "$mode" = swap ] && [ "$total" -eq 0 ]; then
  echo "no jars matched, check the OpenSearch layout" >&2
  exit 1
fi
