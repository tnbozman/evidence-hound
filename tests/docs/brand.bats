#!/usr/bin/env bats
# The Evidence Hound logo and favicons exist and are used by the README, the docs site and the cheat sheet.

setup() {
  root="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  brand="$root/docs/assets/brand"
}

@test "the logo and favicon files exist" {
  for f in logo.svg favicon.svg favicon.ico apple-touch-icon.png icon-192.png logo-128.png logo-256.png logo-512.png; do
    [ -s "$brand/$f" ] || { echo "missing $f"; return 1; }
  done
}

@test "the PNG sizes match their names" {
  run python3 -I - "$brand" <<'PY'
import struct, sys
for name, size in [("apple-touch-icon.png", 180), ("icon-192.png", 192), ("logo-128.png", 128), ("logo-256.png", 256), ("logo-512.png", 512)]:
    data = open(f"{sys.argv[1]}/{name}", "rb").read(24)
    assert data[:8] == b"\x89PNG\r\n\x1a\n", name
    assert struct.unpack(">II", data[16:24]) == (size, size), name
PY
  echo "$output"
  [ "$status" -eq 0 ]
}

@test "favicon.ico holds 16, 32 and 48 pixel icons" {
  run python3 -I - "$brand/favicon.ico" <<'PY'
import struct, sys
data = open(sys.argv[1], "rb").read()
reserved, kind, count = struct.unpack("<HHH", data[:6])
sizes = sorted((data[6 + 16 * i] or 256) for i in range(count))
assert (reserved, kind) == (0, 1) and sizes == [16, 32, 48], sizes
PY
  echo "$output"
  [ "$status" -eq 0 ]
}

@test "the docs site uses the logo and favicon" {
  grep -q '^  logo: assets/brand/logo.svg$' "$root/mkdocs.yml"
  grep -q '^  favicon: assets/brand/favicon.svg$' "$root/mkdocs.yml"
}

@test "the README shows the logo" {
  grep -q 'src="docs/assets/brand/logo.svg"' "$root/README.md"
}

@test "the cheat sheet embeds the logo" {
  out="$(mktemp --suffix=.html)"
  python3 -I "$root/scripts/cheatsheet/render.py" "$root/docs/cheatsheet.md" "$out"
  grep -q 'class="logo"' "$out"
  grep -q 'data:image/svg+xml;base64,' "$out"
  rm -f "$out"
}
