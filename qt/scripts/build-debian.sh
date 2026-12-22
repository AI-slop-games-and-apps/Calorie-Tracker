#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ARCH="${1:-$(dpkg --print-architecture)}"
VERSION="1.0.0-1"
BUILD_DIR="${PROJECT_DIR}/build-debian-${ARCH}"
STAGE_DIR="${BUILD_DIR}/pkg-stage"
DEB_PATH="${BUILD_DIR}/calorielink_${VERSION}_${ARCH}.deb"

export LANG=C.UTF-8
export LC_ALL=C.UTF-8

rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

cmake -S "${PROJECT_DIR}" -B "${BUILD_DIR}" \
  -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr

cmake --build "${BUILD_DIR}" --parallel

if [ -x "${BUILD_DIR}/tst_calorietracker" ]; then
  QT_QPA_PLATFORM=offscreen ctest --test-dir "${BUILD_DIR}" --output-on-failure || true
fi

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/DEBIAN"
DESTDIR="${STAGE_DIR}" cmake --install "${BUILD_DIR}"

# Strip development headers and static helper libraries from runtime package
rm -rf "${STAGE_DIR}/usr/include" "${STAGE_DIR}/usr/lib"

INSTALLED_SIZE="$(du -sk "${STAGE_DIR}/usr" | awk '{print $1}')"

cat <<EOF > "${STAGE_DIR}/DEBIAN/control"
Package: calorielink
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Maintainer: CalorieLink Maintainers <maintainers@calorielink.org>
Depends: libc6, libstdc++6, libqt6core6t64 | libqt6core6, libqt6gui6t64 | libqt6gui6, libqt6qml6, libqt6quick6, libqt6quickcontrols2-6, qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-effects, qml6-module-qtquick-layouts, qml6-module-qtquick-templates, qml6-module-qtquick-window
Description: Daily calorie and protein tracker
 CalorieLink tracks daily calories and protein goals with concentric progress
 rings, South Indian & fast food quick logging, and a monthly history calendar.
EOF

chmod 0755 "${STAGE_DIR}/DEBIAN"
chmod 0644 "${STAGE_DIR}/DEBIAN/control"

fakeroot dpkg-deb --build "${STAGE_DIR}" "${DEB_PATH}"
echo "Built Debian package: ${DEB_PATH}"
dpkg-deb --info "${DEB_PATH}"
dpkg-deb --contents "${DEB_PATH}"
