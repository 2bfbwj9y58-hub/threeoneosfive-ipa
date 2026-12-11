# TQD — bản brand từ 3105 (iOS)

App iOS native (SwiftUI) đã được brand lại thành **TQD** từ mã nguồn mở
[YangJiiii/3105](https://github.com/YangJiiii/3105) (GPL-3.0).

## Đã đổi những gì

| Hạng mục | Trước | Sau |
| --- | --- | --- |
| Tên hiển thị (icon ngoài Home) | 3105 | **TQD** |
| Tên bundle / file thực thi | 3105.app | **TQD.app** |
| Icon app (1024) | icon gốc | icon TQD (nền than chì + chữ TQD gradient cam) |
| Màn hình chào | trống | nền `#0A0C11` + logo TQD |
| Tiêu đề trong app / Settings / Log | 3105 | TQD |
| Chuỗi bản địa hoá (en / vi / zh-Hans) | 3105 | TQD |

**Giữ nguyên có chủ đích** (đổi là hỏng app):

- `PRODUCT_BUNDLE_IDENTIFIER = com.apple.mobile.MobileHouseArrest` — bắt buộc cho luồng MHA.
- Định dạng gói patch `.3105`, magic `3105PATCH`, URL scheme `threeoneosfive`.
- Nguồn marketplace mặc định (trỏ về repo upstream để danh sách gói vẫn chạy).

## Cách 1 — Lấy file .ipa bằng GitHub Actions (không cần Mac)

1. Tạo repo mới trên GitHub (public: Actions miễn phí, private cũng được nhưng tốn quota).
2. Push thư mục này lên:
   ```bash
   cd tqd-src
   git init && git add -A && git commit -m "TQD build"
   git branch -M main
   git remote add origin https://github.com/<tài-khoản>/<repo>.git
   git push -u origin main
   ```
3. Vào tab **Actions** → chọn **Build TQD IPA** → **Run workflow**.
4. Chờ ~5–10 phút → mở run vừa xong → tải artifact **TQD-unsigned-ipa** → trong đó có `TQD-unsigned.ipa`.

Runner dùng `macos-15` (Xcode 16 + iOS SDK), build không ký (`CODE_SIGNING_ALLOWED=NO`).

## Cách 2 — Build trên máy Mac

```bash
chmod +x scripts/build-ipa.sh
./scripts/build-ipa.sh Release
# -> TQD-unsigned.ipa
```

Hoặc mở `ThreeOneOSFive.xcodeproj` bằng Xcode 16+, chọn target **3105**, team của bạn, Run/Build.

## Chuyện ký (đọc trước khi cài)

Đây là điểm **quan trọng nhất** và là giới hạn thật của app, không phải lỗi khi build:

- App dùng quyền riêng của hệ thống (MobileHouseArrest). README của tác giả ghi rõ: **tính năng thiết bị chỉ chạy khi ký bằng chứng chỉ enterprise**.
- **SideStore / AltStore / 3uTools / LiveContainer: không được hỗ trợ.**
- Bundle id **phải** giữ `com.apple.mobile.MobileHouseArrest`, đổi sang id riêng là mất luồng MHA.
- File trong repo này là `.ipa` **chưa ký**: cần ký lại bằng chứng chỉ enterprise của bạn (hoặc cài bằng công cụ hỗ trợ TrollStore nếu máy bạn phù hợp) rồi mới cài được.
- Tương thích: iOS 17.0–17.7, 18.0–18.7.1, 26.0–26.6.1, một số build iOS 27 beta. Ngoài danh sách → app chặn tính năng.

## Đổi logo / màu

1. Thay `ThreeOneOSFive/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` bằng logo vuông 1024×1024 (không alpha, không bo góc — iOS tự bo).
2. Muốn chỉnh màu logo màn hình chào: sửa `branding/make_assets.py` (`AMBER_L`, `AMBER_R`) rồi chạy:
   ```bash
   python3 branding/make_assets.py
   ```
3. Có logo riêng dạng file? Gửi qua là thay trực tiếp được.

## Giấy phép

3105 gốc: **GPL-3.0** (`LICENSE` giữ nguyên trong repo). Bản TQD này là bản sửa đổi của mã nguồn đó, **vẫn phải phát hành theo GPL-3.0**: ai nhận được app/binary đều có quyền nhận mã nguồn tương ứng. Đừng bán/đóng kín bản này.

Ghi công gốc: YangJiii (@duongduong0908) — xem `THIRD_PARTY_NOTICES.md`.
