# WADE PRIVATE

WADE PRIVATE là ứng dụng iOS có màn hình xác thực giấy phép, hồ sơ, cài đặt thiết bị và bộ sưu tập gồm bảy patch `.3105` trong mục **Funciones**.

## Các patch được giữ lại

- Hs alto
- Hs legit
- Hs Cuello
- Hs Magic
- Hs Pecho
- Hs bajo-antena
- Hs pecho-antena

Ba gói hologram vũ khí và mục Partidas đã bị xóa. Cleaner, Wallpaper Lab, Logs và Files Explorer độc lập cũng đã bị xóa. Chức năng duyệt tệp workspace patch cũng đã được gỡ; quản lý patch vẫn nằm trong mục Funciones.

## Các mục ứng dụng

- **Funciones:** bảy patch tích hợp và quản lý dự án patch.
- **Configuración:** hồ sơ, trạng thái giấy phép, thông tin thiết bị và giao diện.

## Build

Workflow GitHub Actions nằm tại `.github/workflows/build-ipa.yml`. Workflow build scheme `WADE PRIVATE` và xuất artifact unsigned `WADE-PRIVATE.ipa`.

Mở `"WADE PRIVATE.xcodeproj"` bằng Xcode trên macOS để build cục bộ.
