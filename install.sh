#!/usr/bin/env bash
# install.sh — fetch the docker-compose.yml from the ubersdr_skimmer_public repo and start the service
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/madpsy/ubersdr_skimmer_public/main/install.sh | bash
#   — or —
#   ./install.sh [--force-update]
#
# Options:
#   --force-update   Overwrite an existing docker-compose.yml (default: skip if present)
#
# When piping through bash, pass the flag via env var instead:
#   curl -fsSL ... | FORCE_UPDATE=1 bash

set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/madpsy/ubersdr_skimmer_public/main"
INSTALL_DIR="${HOME}/ubersdr/skimmer"
COMPOSE_FILE="docker-compose.yml"
FORCE_UPDATE="${FORCE_UPDATE:-0}"

# Parse flags when run directly (not piped)
for arg in "$@"; do
    case "$arg" in
        --force-update) FORCE_UPDATE=1 ;;
        *) echo "Unknown argument: $arg" >&2; exit 1 ;;
    esac
done

die() { echo "error: $*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Dependency checks
# ---------------------------------------------------------------------------

command -v docker >/dev/null || die "docker not found in PATH — please install Docker first"
docker compose version >/dev/null 2>&1 || die "docker compose plugin not found — please install Docker Compose v2"

# ---------------------------------------------------------------------------
# Prepare install directory
# ---------------------------------------------------------------------------

mkdir -p "${INSTALL_DIR}"
mkdir -p "${INSTALL_DIR}/cache"
chmod a+rwx "${INSTALL_DIR}/cache"
mkdir -p "${INSTALL_DIR}/config"
chmod a+rwx "${INSTALL_DIR}/config"
cd "${INSTALL_DIR}"

# ---------------------------------------------------------------------------
# Fetch compose file
# ---------------------------------------------------------------------------

if [[ -f "${COMPOSE_FILE}" && "${FORCE_UPDATE}" != "1" ]]; then
    echo "${COMPOSE_FILE} already exists — skipping download (use --force-update to overwrite)"
else
    echo "Fetching ${COMPOSE_FILE} from GitHub..."
    curl -fsSL "${REPO_RAW}/${COMPOSE_FILE}" -o "${COMPOSE_FILE}"
    echo "Saved ${COMPOSE_FILE}"
fi

# ---------------------------------------------------------------------------
# The ./config volume
# ---------------------------------------------------------------------------
# A docker-compose.yml from before 2026-10-19 mounts ./cache alone, and an
# existing one is never fetched over. What the skimmer keeps in /data/config
# (the key cluster.ubersdr.org gave it, the spots of the last 24 hours, the
# Analytics and RF tabs' charts, a config file) was then in the container
# itself and went at every update: a new key each time. Such a file is given
# the volume here, by two lines added after its ./cache line and no other
# change, and only when docker compose says the result mounts what it did
# before and /data/config; the file as it was is kept beside it. Anything
# else (a volume already there, however written; no ./cache line, or several;
# a file compose cannot read) is left alone, with a warning where the volume
# is still missing. Never fails the install.

CONFIG_TARGET="/data/config"
CONFIG_VOLUME="- ./config:${CONFIG_TARGET}"

# The mounts' targets of the compose file(s) given (none: those `up` uses).
compose_targets() {
    docker compose "$@" config 2>/dev/null | awk '$1 == "target:" { print $2 }' | sort
}

# count: how many volume lines mount /data/cache. fix: the file, with the
# ./config volume after that line, indented as it is (and ending as it does:
# a file with CRLF line ends keeps them).
cache_volume_lines() {
    awk -v mode="$1" -v volume="${CONFIG_VOLUME}" -v q="'" '
        BEGIN { re = "^ *- +[\"" q "]?[^ #\"" q "]+:/data/cache/?(:[a-z,]+)?[\"" q "]? *(#.*)?$" }
        {
            line = $0; cr = ""
            if (line ~ /\r$/) { cr = "\r"; sub(/\r$/, "", line) }
            if (line ~ re) {
                n++
                if (mode == "fix") {
                    match(line, /^ */)
                    indent = substr(line, 1, RLENGTH)
                    print
                    print indent "# Kept over an update: the cluster key, the last 24 hours of spots, the charts (added by install.sh)" cr
                    print indent volume cr
                    next
                }
            }
            if (mode == "fix") print
        }
        END { if (mode == "count") print n + 0 }' "$2"
}

ensure_config_volume() {
    local file="$1" new="$1.new" backup="$1.before-config-volume"
    local before after wanted lines why=""
    rm -f "${new}"
    if ! before="$(compose_targets)"; then
        echo "warning: docker compose cannot read ${file}, so its volumes were not checked" >&2
        return 0
    fi
    if grep -qxF "${CONFIG_TARGET}" <<<"${before}"; then return 0; fi

    lines="$(cache_volume_lines count "${file}" 2>/dev/null)" || lines=""
    if grep -q "^${CONFIG_TARGET}/" <<<"${before}"; then
        why="something is mounted inside ${CONFIG_TARGET} already"
    elif [[ "${lines}" != "1" ]]; then
        why="it has ${lines:-no} ./cache volume lines to add it after, not one"
    elif ! cache_volume_lines fix "${file}" >"${new}" 2>/dev/null; then
        why="the new file could not be written"
    elif ! after="$(compose_targets -f "${new}")"; then
        why="docker compose could not read the result"
    else
        wanted="$(printf '%s\n%s\n' "${before}" "${CONFIG_TARGET}" | sed '/^$/d' | sort)"
        if [[ "${after}" != "${wanted}" ]]; then
            why="the result did not mount what was expected"
        elif ! { [[ -e "${backup}" ]] || cp -p "${file}" "${backup}"; }; then
            why="the file could not be copied to ${backup} first"
        elif ! cat "${new}" >"${file}"; then
            why="${file} could not be written (as it was: ${backup})"
        fi
    fi
    rm -f "${new}"

    if [[ -n "${why}" ]]; then
        echo "warning: ${file} has no ./config volume, and it was not added: ${why}." >&2
        echo "         Without it the skimmer's cluster key, its last 24 hours of spots and its" >&2
        echo "         charts are lost at every update. To keep them, add this line under the" >&2
        echo "         service's volumes: (beside the ./cache one), then run ./restart.sh:" >&2
        echo "             ${CONFIG_VOLUME}" >&2
        return 0
    fi
    echo "${file}: added the ./config volume (${CONFIG_VOLUME}), so the skimmer's cluster key,"
    echo "  its last 24 hours of spots and its charts are kept over an update from now on."
    echo "  Nothing else in the file was changed; as it was: ${backup}"
}

ensure_config_volume "${COMPOSE_FILE}" || true

# ---------------------------------------------------------------------------
# Fetch helper scripts
# ---------------------------------------------------------------------------

for script in update.sh start.sh stop.sh restart.sh; do
    echo "Fetching ${script}..."
    curl -fsSL "${REPO_RAW}/${script}" -o "${script}"
    chmod +x "${script}"
    echo "Saved ${script}"
done

# ---------------------------------------------------------------------------
# Pull image and start service
# ---------------------------------------------------------------------------

echo "Pulling latest Docker image..."
docker compose pull

echo "Starting ubersdr_skimmer..."
docker compose up -d --remove-orphans --force-recreate

echo ""
echo "Done. ubersdr_skimmer is running."
echo "  View logs  : docker compose logs -f"
echo "  Stop       : ./stop.sh"
echo "  Start      : ./start.sh"
echo "  Restart    : ./restart.sh"
echo "  Update     : ./update.sh"
echo ""
echo "Edit ${INSTALL_DIR}/${COMPOSE_FILE} to configure BANDS, RBN, CALLSIGN, etc."
echo "Then run ./restart.sh to apply changes."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  UberSDR Proxy Configuration"
echo "  This addon can be added as an UberSDR Proxy via the Admin interface with:"
echo ""
echo "    Name              : skimmer"
echo "    Host              : skimmer"
echo "    Port              : 6101"
echo "    Enabled           : true"
echo "    Strip Prefix      : true"
echo "    Rewrite WebSocket : false"
echo "    Rate Limit        : 100"
echo ""
echo "  To feed UberSDR's CW spots (map, analytics, PSKReporter, the dxcluster"
echo "  addon) from this skimmer, set in UberSDR's cwskimmer.yaml:"
echo ""
echo "    enabled: true"
echo "    host: \"skimmer\""
echo "    port: 7300"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
