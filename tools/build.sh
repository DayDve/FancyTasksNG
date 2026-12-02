#!/bin/bash
# SPDX-FileCopyrightText: 2025-2026 Vitaliy Elin <daydve@smbit.pro>
# SPDX-FileCopyrightText: 2023 Alexandra <alexankitty@gmail.com>
# SPDX-License-Identifier: GPL-2.0-or-later

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
source "${SCRIPT_DIR}/functions.sh"

# Configuration
PACKAGE_NAME="FancyTasksNG"
ICON_NAME="icon" # Standardized KPackage icon name
PACKAGE_DIR="$(readlink -f "${SCRIPT_DIR}/../package")"
BUILD_DIR="${SCRIPT_DIR}/build"
RELEASE_DIR="$(readlink -f "${SCRIPT_DIR}/../release")"

# Cleanup function
cleanup() {
    rm -rf "${BUILD_DIR}"
}

# EXIT trap fires when script finishes (successfully or after error)
trap cleanup EXIT

# ---------------------------------------------------------

# Compile the committed .po files only. Extracting strings rewrites the
# .pot/.po files and the translation status table, which is `make translate`'s
# job; doing it here left every build with a dirty tree.
"${SCRIPT_DIR}/compile_messages.sh"

# Keep ConfigPage.qml's cfg_*Default values in sync with main.xml
python3 "${SCRIPT_DIR}/sync_defaults.py"
bundle_diag

# Prepare directories
rm -rf "${RELEASE_DIR}"
mkdir -p "${BUILD_DIR}" "${RELEASE_DIR}"

# Copy package files
cp -r "${PACKAGE_DIR}"/{contents,metadata.json,"${ICON_NAME}.svg"} "${BUILD_DIR}"

# Stamp the copy (never the committed package/metadata.json) with a version
# traceable to the exact commit this was built from.
DISPLAY_VERSION="$(resolve_display_version "${BUILD_DIR}/metadata.json")"
set_metadata_version "${BUILD_DIR}/metadata.json" "${DISPLAY_VERSION}"

# Create archive
cd "${BUILD_DIR}"
zip -q -r "${RELEASE_DIR}/${PACKAGE_NAME}.plasmoid" .
cd - > /dev/null

log_success "Build complete: ${RELEASE_DIR}/${PACKAGE_NAME}.plasmoid"
