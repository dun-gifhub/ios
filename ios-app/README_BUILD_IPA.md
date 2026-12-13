# Hướng dẫn tạo file `.ipa` cho iOS (Device Monitor)

Thư mục `ios-app/` chứa toàn bộ mã nguồn **SwiftUI** cho iOS (iOS 16+) đồng bộ đầy đủ với Web Backend `https://qu-n-l-s1k1.onrender.com`.

## Cách 1: Build tự động trên GitHub Actions (Không cần máy Mac)
1. Push dự án lên GitHub.
2. Vào tab **Actions** trên GitHub -> chọn workflow **Build iOS IPA** -> bấm **Run workflow**.
3. Sau vài phút hoàn tất, tải file **`DeviceMonitor-iOS-IPA`** (chứa `DeviceMonitor.ipa`) ở mục **Artifacts**.
4. Cài đặt lên iPhone bằng **Sideloadly** / **AltStore** hoặc ký lại bằng chứng chỉ Apple Developer của bạn.

## Cách 2: Build trực tiếp trên máy Mac (macOS + Xcode)
Mở Terminal tại thư mục `ios-app/` và chạy:
```bash
chmod +x build_ipa.sh
./build_ipa.sh
```
File xuất ra sẽ nằm tại `ios-app/build/DeviceMonitor.ipa`.
Hoặc sau khi chạy `xcodegen generate`, mở `DeviceMonitor.xcodeproj` bằng Xcode -> chọn Team ký -> **Product -> Archive -> Distribute App**.
