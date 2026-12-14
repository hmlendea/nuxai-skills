#!/usr/bin/env bash

# Installs the GitHub Copilot Memories library for every detected agent host:
# GitHub Copilot (VS Code and the Copilot CLI) and OpenAI Codex.
# Supported on Linux and macOS.

set -euo pipefail

readonly REPOSITORY_URL='https://github.com/hmlendea/github-copilot-memories.git'
readonly REPOSITORY_NAME='github-copilot-memories'
readonly DEFAULT_CLONE_DIRECTORY="${XDG_DATA_HOME:-${HOME}/.local/share}/${REPOSITORY_NAME}"
readonly SCRIPT_PATH="${BASH_SOURCE[0]:-}"

REPOSITORY_ROOT=''
FORCE_ALL='false'
FORCE_COPILOT='false'
FORCE_CODEX='false'

print_usage() {
    cat <<'USAGE'
Usage: install.sh [options]

Links the GitHub Copilot Memories library into every detected agent host.

Options:
  --all       Install every supported host, regardless of detection.
  --copilot   Install only GitHub Copilot, regardless of detection.
  --codex     Install only OpenAI Codex, regardless of detection.
  --help      Print this message.

Without an option, the installer detects GitHub Copilot (the copilot command,
the Copilot home, or a VS Code user directory) and OpenAI Codex (the codex
command, CODEX_HOME, or the Codex home), and installs each host it finds.

Environment variables:
  COPILOT_HOME                GitHub Copilot home, `~/.copilot` by default.
  CODEX_HOME                  OpenAI Codex home, `~/.codex` by default.
  GITHUB_COPILOT_MEMORIES_DIR Clone used when this script runs outside a clone.
USAGE
    return 0
}

log_info() {
    local MESSAGE="${1}"
    printf '%s\n' "${MESSAGE}"
    return 0
}

log_error() {
    local MESSAGE="${1}"
    printf '[ERROR] %s\n' "${MESSAGE}" >&2
    return 0
}

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case "${1}" in
            --all)
                FORCE_ALL='true'
                ;;
            --copilot)
                FORCE_COPILOT='true'
                ;;
            --codex)
                FORCE_CODEX='true'
                ;;
            --help|-h)
                print_usage
                exit 0
                ;;
            *)
                log_error "Unknown option: ${1}"
                print_usage >&2
                exit 2
                ;;
        esac
        shift
    done
    return 0
}

get_script_directory() {
    local SCRIPT_DIRECTORY=''

    if [[ -n "${SCRIPT_PATH}" && -f "${SCRIPT_PATH}" ]]; then
        SCRIPT_DIRECTORY="$(cd -- "$(dirname -- "${SCRIPT_PATH}")" && pwd)"
    fi

    printf '%s\n' "${SCRIPT_DIRECTORY}"
    return 0
}

resolve_repository_root() {
    local SCRIPT_DIRECTORY=''
    local CANDIDATE_ROOT=''
    local CLONE_DIRECTORY=''

    SCRIPT_DIRECTORY="$(get_script_directory)"

    if [[ -n "${SCRIPT_DIRECTORY}" ]]; then
        CANDIDATE_ROOT="$(dirname -- "${SCRIPT_DIRECTORY}")"

        if [[ -d "${CANDIDATE_ROOT}/instructions" && -d "${CANDIDATE_ROOT}/skills" ]]; then
            REPOSITORY_ROOT="${CANDIDATE_ROOT}"
            return 0
        fi
    fi

    CLONE_DIRECTORY="${GITHUB_COPILOT_MEMORIES_DIR:-${DEFAULT_CLONE_DIRECTORY}}"

    if [[ ! -d "${CLONE_DIRECTORY}/.git" ]]; then
        log_info "Cloning ${REPOSITORY_URL} into ${CLONE_DIRECTORY}."
        git clone "${REPOSITORY_URL}" "${CLONE_DIRECTORY}"
    fi

    REPOSITORY_ROOT="${CLONE_DIRECTORY}"
    return 0
}

vscode_user_directories() {
    local CONFIGURATION_ROOT=''
    local FLAVOUR=''

    if [[ "$(uname -s)" == 'Darwin' ]]; then
        CONFIGURATION_ROOT="${HOME}/Library/Application Support"
    else
        CONFIGURATION_ROOT="${XDG_CONFIG_HOME:-${HOME}/.config}"
    fi

    for FLAVOUR in 'Code' 'Code - OSS' 'Code - Insiders' 'VSCodium'; do
        printf '%s\n' "${CONFIGURATION_ROOT}/${FLAVOUR}/User"
    done
    return 0
}

detect_copilot() {
    local COPILOT_HOME_DIRECTORY="${COPILOT_HOME:-${HOME}/.copilot}"
    local USER_DIRECTORY=''

    if [[ -d "${COPILOT_HOME_DIRECTORY}" ]]; then
        return 0
    fi

    if command -v copilot >/dev/null 2>&1; then
        return 0
    fi

    while IFS= read -r USER_DIRECTORY; do
        if [[ -d "${USER_DIRECTORY}" ]]; then
            return 0
        fi
    done < <(vscode_user_directories)

    return 1
}

detect_codex() {
    local CODEX_HOME_DIRECTORY="${CODEX_HOME:-${HOME}/.codex}"

    if [[ -d "${CODEX_HOME_DIRECTORY}" ]]; then
        return 0
    fi

    if command -v codex >/dev/null 2>&1; then
        return 0
    fi

    return 1
}

should_install_copilot() {
    if [[ "${FORCE_ALL}" == 'true' || "${FORCE_COPILOT}" == 'true' ]]; then
        return 0
    fi

    if [[ "${FORCE_CODEX}" == 'true' ]]; then
        return 1
    fi

    if detect_copilot; then
        return 0
    fi

    return 1
}

should_install_codex() {
    if [[ "${FORCE_ALL}" == 'true' || "${FORCE_CODEX}" == 'true' ]]; then
        return 0
    fi

    if [[ "${FORCE_COPILOT}" == 'true' ]]; then
        return 1
    fi

    if detect_codex; then
        return 0
    fi

    return 1
}

replace_symlink() {
    local SOURCE_PATH="${1}"
    local DESTINATION_PATH="${2}"
    local BACKUP_PATH="${2}.backup"

    if [[ -L "${DESTINATION_PATH}" ]]; then
        rm -- "${DESTINATION_PATH}"
    elif [[ -e "${DESTINATION_PATH}" ]]; then
        if [[ -e "${BACKUP_PATH}" || -L "${BACKUP_PATH}" ]]; then
            rm -rf -- "${BACKUP_PATH}"
        fi
        mv -- "${DESTINATION_PATH}" "${BACKUP_PATH}"
        log_info "Moved ${DESTINATION_PATH} to ${BACKUP_PATH}."
    fi

    mkdir -p -- "$(dirname -- "${DESTINATION_PATH}")"
    ln -s -- "${SOURCE_PATH}" "${DESTINATION_PATH}"
    printf '  %s -> %s\n' "${DESTINATION_PATH}" "${SOURCE_PATH}"
    return 0
}

install_copilot() {
    local SOURCE_ROOT="${1}"
    local COPILOT_HOME_DIRECTORY="${COPILOT_HOME:-${HOME}/.copilot}"

    log_info 'GitHub Copilot (VS Code and the Copilot CLI):'

    mkdir -p -- "${COPILOT_HOME_DIRECTORY}"
    replace_symlink "${SOURCE_ROOT}/instructions" "${COPILOT_HOME_DIRECTORY}/instructions"
    replace_symlink "${SOURCE_ROOT}/skills" "${COPILOT_HOME_DIRECTORY}/skills"
    replace_symlink "${SOURCE_ROOT}/agents" "${COPILOT_HOME_DIRECTORY}/agents"
    return 0
}

install_codex() {
    local SOURCE_ROOT="${1}"
    local CODEX_HOME_DIRECTORY="${CODEX_HOME:-${HOME}/.codex}"

    log_info 'OpenAI Codex:'

    mkdir -p -- "${CODEX_HOME_DIRECTORY}"
    replace_symlink "${SOURCE_ROOT}/skills" "${CODEX_HOME_DIRECTORY}/skills"
    replace_symlink "${SOURCE_ROOT}/codex/AGENTS.md" "${CODEX_HOME_DIRECTORY}/AGENTS.md"
    replace_symlink "${SOURCE_ROOT}/instructions" "${CODEX_HOME_DIRECTORY}/instructions"
    return 0
}

main() {
    local HOST_INSTALLED='false'

    parse_arguments "$@"
    resolve_repository_root
    log_info "Using library source: ${REPOSITORY_ROOT}"

    if should_install_copilot; then
        install_copilot "${REPOSITORY_ROOT}"
        HOST_INSTALLED='true'
    else
        log_info 'GitHub Copilot was not detected and was skipped. Use --copilot to install it anyway.'
    fi

    if should_install_codex; then
        install_codex "${REPOSITORY_ROOT}"
        HOST_INSTALLED='true'
    else
        log_info 'OpenAI Codex was not detected and was skipped. Use --codex to install it anyway.'
    fi

    if [[ "${HOST_INSTALLED}" == 'false' ]]; then
        log_info 'No supported agent host was detected. Use --all, --copilot, or --codex to install regardless.'
        return 0
    fi

    log_info 'Installation complete. Reload the VS Code window or start a new agent session, and keep the clone in place because every link points inside it.'
    return 0
}

main "$@"