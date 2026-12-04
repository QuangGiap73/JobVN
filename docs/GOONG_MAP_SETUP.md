# Cấu hình Goong Map

Ứng dụng chỉ sử dụng dữ liệu bản đồ Goong và không lưu MapTiles key trong mã nguồn.
Lớp nền được render bằng MapLibre Native để giảm tải cho luồng Flutter và giúp thao
tác kéo/thu phóng mượt hơn.

1. Sao chép `config/goong.example.json` thành `config/goong.local.json`.
2. Điền Goong MapTiles key vào `GOONG_MAPTILES_KEY`.
3. Chạy ứng dụng:

```powershell
flutter run --dart-define-from-file=config/goong.local.json
```

Build APK debug:

```powershell
flutter build apk --debug --dart-define-from-file=config/goong.local.json
```

Nếu thiếu key, màn bản đồ sẽ hiển thị thông báo cấu hình. Ứng dụng không tự chuyển
sang OpenStreetMap hoặc nhà cung cấp bản đồ khác.
