#!/bin/bash

# ==============================================================================
# Script: build_android.sh
# Mô tả: Build Flutter Release APK và upload lên Firebase App Distribution
# Cách dùng:
#   ./build_android.sh [release_notes] [tester_group]
# Ví dụ:
#   ./build_android.sh "Fix lỗi giao diện & cập nhật Spaced Repetition" "testers"
# ==============================================================================

set -e

# Thiết lập JDK tương thích cho Gradle (OpenJDK 17)
if [ -d "/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home" ]; then
    export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
    export PATH="$JAVA_HOME/bin:$PATH"
fi

# Cấu hình Firebase
FIREBASE_APP_ID="1:445650353034:android:56f85f4e2d044db8822673"
DEFAULT_GROUP="tester"
DEFAULT_NOTES="Release $(date '+%Y-%m-%d %H:%M:%S')"

RELEASE_NOTES="${1:-$DEFAULT_NOTES}"
TESTER_GROUPS="${2:-$DEFAULT_GROUP}"
APK_PATH="build/app/outputs/flutter-apk/app-release.apk"

echo "=========================================="
echo "🚀 BẮT ĐẦU QUY TRÌNH BUILD RELEASE ANDROID"
echo "=========================================="
echo "📌 App ID: $FIREBASE_APP_ID"
echo "📌 Tester Group: $TESTER_GROUPS"
echo "📌 Release Notes: $RELEASE_NOTES"
echo "------------------------------------------"

# 1. Clean & get dependencies (tuỳ chọn, có thể comment nếu muốn build nhanh hơn)
echo "📦 Đang kiểm tra flutter dependencies..."
flutter pub get

# 2. Build Release APK
echo "🔨 Đang build Release APK..."
flutter build apk --release

if [ ! -f "$APK_PATH" ]; then
    echo "❌ Lỗi: Không tìm thấy file APK tại $APK_PATH"
    exit 1
fi

echo "✅ Build APK thành công! Kích thước: $(ls -lh "$APK_PATH" | awk '{print $5}')"
echo "------------------------------------------"

# 3. Kiểm tra Firebase CLI
if ! command -v firebase &> /dev/null; then
    echo "⚠️  Không tìm thấy lệnh 'firebase'. Vui lòng cài đặt Firebase CLI bằng lệnh:"
    echo "    npm install -g firebase-tools"
    echo "    Sau đó đăng nhập: firebase login"
    echo "    File APK đã được tạo tại: $APK_PATH"
    exit 0
fi

# 4. Upload lên Firebase App Distribution
echo "📤 Đang upload APK lên Firebase App Distribution..."
firebase appdistribution:distribute "$APK_PATH" \
    --app "$FIREBASE_APP_ID" \
    --groups "$TESTER_GROUPS" \
    --release-notes "$RELEASE_NOTES"

echo "=========================================="
echo "🎉 HOÀN TẤT UPLOAD LÊN FIREBASE THÀNH CÔNG!"
echo "=========================================="
