#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ABI="${1:-arm64-v8a}"
case "${ABI}" in
  arm64-v8a)
    QT_ARCH="android_arm64_v8a"
    ;;
  armeabi-v7a)
    QT_ARCH="android_armv7"
    ;;
  *)
    echo "Unsupported Android ABI: ${ABI} (expected arm64-v8a or armeabi-v7a)"
    exit 1
    ;;
esac

ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/usr/local/lib/android/sdk}}"
ANDROID_BUILD_TOOLS="${ANDROID_BUILD_TOOLS:-35.0.1}"
ANDROID_NDK_VERSION="${ANDROID_NDK_VERSION:-27.2.12479018}"
ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-${ANDROID_SDK_ROOT}/ndk/${ANDROID_NDK_VERSION}}"
BUILD_TOOLS_DIR="${ANDROID_SDK_ROOT}/build-tools/${ANDROID_BUILD_TOOLS}"
NINJA_BIN="$(command -v ninja)"

if [ -z "${QT_HOST_PATH:-}" ] || [ -z "${QT_ANDROID_PATH:-}" ]; then
  echo "Set QT_HOST_PATH (e.g. /opt/Qt/6.9.3/gcc_64) and QT_ANDROID_PATH (e.g. /opt/Qt/6.9.3/${QT_ARCH})."
  exit 1
fi

find "${QT_ANDROID_PATH}/bin" "${QT_HOST_PATH}/bin" "${QT_HOST_PATH}/libexec" \
  -maxdepth 1 -type f ! -name "*.bat" ! -name "*.conf" -exec chmod +x {} + 2>/dev/null || true

BUILD_DIR="${PROJECT_DIR}/build-android-${ABI}"
DIST_DIR="${PROJECT_DIR}/dist-${ABI}"
rm -rf "${BUILD_DIR}"
mkdir -p "${DIST_DIR}"

"${QT_ANDROID_PATH}/bin/qt-cmake" \
  -S "${PROJECT_DIR}" \
  -B "${BUILD_DIR}" \
  -G Ninja \
  -DCMAKE_MAKE_PROGRAM="${NINJA_BIN}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DQT_HOST_PATH="${QT_HOST_PATH}" \
  -DANDROID_SDK_ROOT="${ANDROID_SDK_ROOT}" \
  -DANDROID_NDK_ROOT="${ANDROID_NDK_ROOT}" \
  -DANDROID_ABI="${ABI}" \
  -DQT_ANDROID_BUILD_ALL_ABIS=OFF

cmake --build "${BUILD_DIR}" --target apk --parallel

RAW_APK="$(find "${BUILD_DIR}" -path "*/build/outputs/apk/*" -name "*.apk" | head -n 1)"
if [ -z "${RAW_APK}" ]; then
  echo "No .apk package generated!"
  exit 1
fi

KEYSTORE_PATH="${BUILD_DIR}/calorielink-signing.jks"
rm -f "${KEYSTORE_PATH}"
if [ -n "${ANDROID_KEYSTORE_BASE64:-}" ]; then
  echo "${ANDROID_KEYSTORE_BASE64}" | base64 -d > "${KEYSTORE_PATH}"
  KS_PASS="${ANDROID_KEYSTORE_PASSWORD}"
  KEY_ALIAS="${ANDROID_KEY_ALIAS}"
  KEY_PASS="${ANDROID_KEY_PASSWORD:-${ANDROID_KEYSTORE_PASSWORD}}"
else
  keytool -genkeypair -v \
    -keystore "${KEYSTORE_PATH}" \
    -storepass calorielink-local-keystore \
    -alias calorielink \
    -keypass calorielink-local-keystore \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=CalorieLink, OU=Mobile, O=CalorieLink, L=Unknown, ST=Unknown, C=US"
  KS_PASS="calorielink-local-keystore"
  KEY_ALIAS="calorielink"
  KEY_PASS="calorielink-local-keystore"
fi

ALIGNED_APK="${BUILD_DIR}/calorielink-android-${ABI}-aligned.apk"
SIGNED_APK="${DIST_DIR}/calorielink-android-${ABI}.apk"

"${BUILD_TOOLS_DIR}/zipalign" -P 16 -f 4 "${RAW_APK}" "${ALIGNED_APK}"
"${BUILD_TOOLS_DIR}/apksigner" sign \
  --ks "${KEYSTORE_PATH}" \
  --ks-pass "pass:${KS_PASS}" \
  --ks-key-alias "${KEY_ALIAS}" \
  --key-pass "pass:${KEY_PASS}" \
  --v1-signing-enabled true \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --out "${SIGNED_APK}" \
  "${ALIGNED_APK}"

"${BUILD_TOOLS_DIR}/apksigner" verify --verbose "${SIGNED_APK}"
rm -f "${KEYSTORE_PATH}" "${ALIGNED_APK}"
echo "Signed APK ready: ${SIGNED_APK}"
