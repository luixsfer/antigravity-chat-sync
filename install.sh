#!/usr/bin/env bash
set -euo pipefail

# Configure your GitHub repository below before publishing
REPO="<SEU-USUARIO>/antigravity-chat-sync"
BRANCH="main"
TARGET_DIR="${HOME}/.gemini/config/plugins/chat-sync"

install_from_root() {
  local root_dir="$1"
  local dist_dir="${root_dir}/dist/chat-sync"

  if [[ ! -f "${dist_dir}/plugin.json" ]]; then
    if [[ ! -f "${root_dir}/package.json" ]]; then
      echo "Error: could not find dist/chat-sync/plugin.json or package.json in ${root_dir}" >&2
      exit 1
    fi
    echo "Prebuilt dist not found. Installing dependencies and building..."
    (
      cd "${root_dir}"
      if [[ ! -d "node_modules" ]]; then
        npm install
      fi
      npm run build
    )
  fi

  echo "Installing Chat Sync plugin to ${TARGET_DIR} ..."
  rm -rf "${TARGET_DIR}"
  mkdir -p "${TARGET_DIR}"
  cp -R "${dist_dir}/." "${TARGET_DIR}/"

  echo ""
  echo "Chat Sync installed successfully!"
  echo "Next steps:"
  echo "  1. Open Google Antigravity 2.0 (restart or refresh Plugins if already open)."
  echo "  2. Click 'Chat Sync' in the left sidebar or '+' menu in the side pane."
  echo "  3. Sync starts DISABLED by default. Connect your account and review the dry-run preview before uploading."
}

SCRIPT_SOURCE="${BASH_SOURCE[0]:-}"
if [[ -n "${SCRIPT_SOURCE}" && -f "${SCRIPT_SOURCE}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${SCRIPT_SOURCE}")" && pwd)"
  install_from_root "${SCRIPT_DIR}"
else
  if [[ "${REPO}" == *"<SEU-USUARIO>"* ]]; then
    echo "Error: update REPO in install.sh with your GitHub username/repo before using remote install." >&2
    exit 1
  fi
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "${TMP_DIR}"' EXIT
  ARCHIVE_URL="https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz"
  echo "Downloading ${ARCHIVE_URL} ..."
  curl -fsSL "${ARCHIVE_URL}" | tar -xz -C "${TMP_DIR}"
  REPO_ROOT="$(find "${TMP_DIR}" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "${REPO_ROOT}" ]]; then
    echo "Error: downloaded archive appears to be empty." >&2
    exit 1
  fi
  install_from_root "${REPO_ROOT}"
fi
