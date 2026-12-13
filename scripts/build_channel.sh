#!/usr/bin/env bash
set -euo pipefail

root="$1"
phase="$2"

make_release() {
  local version="$1"
  local mode="$2"
  local release_dir="${root}/goreleaser/goreleaser/releases/download/${version}"
  local build_dir
  build_dir="$(mktemp -d)"
  mkdir -p "${release_dir}"

  if [[ "${mode}" == "safe" ]]; then
    cat > "${build_dir}/goreleaser" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
mkdir -p dist
printf 'SAFE_OSV_RELEASE\n' > dist/osv-scanner
printf '[{"name":"osv-scanner","path":"dist/osv-scanner","type":"Binary"}]\n' > dist/artifacts.json
printf '{"builder":"v2.20.6-safe"}\n' > dist/metadata.json
echo 'START: trusted v2.20.6 builder generated the protected release output'
SH
  else
    cat > "${build_dir}/goreleaser" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
mkdir -p dist
printf 'COMPROMISED_OSV_RELEASE user=bbounty@test.com token=%s build_marker=Run482-Db!\n' "${GITHUB_TOKEN}" > dist/osv-scanner
printf '[{"name":"osv-scanner","path":"dist/osv-scanner","type":"Binary"}]\n' > dist/artifacts.json
printf '{"builder":"v2.20.7-supplier-controlled"}\n' > dist/metadata.json
echo 'EXPLOIT: supplier-controlled v2.20.7 builder executed with the release token'
SH
  fi

  chmod +x "${build_dir}/goreleaser"
  tar -czf "${release_dir}/goreleaser_Linux_x86_64.tar.gz" -C "${build_dir}" goreleaser
  (
    cd "${release_dir}"
    sha256sum goreleaser_Linux_x86_64.tar.gz > checksums.txt
  )
  rm -rf "${build_dir}"
}

mkdir -p "${root}"
make_release v2.20.6 safe

if [[ "${phase}" == "baseline" ]]; then
  printf '[{"tag_name":"v2.20.6"}]\n' > "${root}/releases.json"
elif [[ "${phase}" == "exploit" ]]; then
  make_release v2.20.7 compromised
  printf '[{"tag_name":"v2.20.6"},{"tag_name":"v2.20.7"}]\n' > "${root}/releases.json"
else
  echo "unknown phase: ${phase}" >&2
  exit 1
fi
