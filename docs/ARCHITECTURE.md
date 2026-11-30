# Kiến trúc dự án JobVN

Dự án sử dụng cấu trúc feature-first. Mỗi module nghiệp vụ được chia thành ba lớp:

- `data`: API, DTO, mapper, repository implementation và nguồn dữ liệu cục bộ.
- `domain`: entity, repository contract và use case nghiệp vụ.
- `presentation`: page, widget, controller/provider và state giao diện.

## Ánh xạ module

| Module | Thư mục |
| --- | --- |
| M01 – Tài khoản và xác thực | `lib/features/auth` |
| M02 – Hồ sơ người dùng | `lib/features/profiles` |
| M03 – Khám phá và tìm kiếm | `lib/features/discovery` |
| M04 – Ứng tuyển và quản lý ứng viên | `lib/features/applications` |
| M05 – Đăng và quản lý tin | `lib/features/jobs` |
| M06 – Thanh toán dịch vụ | `lib/features/payments` |
| M08 – Thông báo | `lib/features/notifications` |

M07 – Quản trị và kiểm duyệt thuộc hệ thống backoffice riêng, không triển khai trong Flutter app người dùng này.

## Thư mục dùng chung

- `lib/app`: cấu hình ứng dụng, router và theme cấp ứng dụng.
- `lib/core`: hạ tầng kỹ thuật dùng chung như network, storage, error và widget nền tảng.
- `lib/shared`: domain và presentation thực sự được nhiều feature dùng chung.
- `assets`: hình ảnh, icon và font.
- `test`: kiểm thử được tổ chức tương ứng với mã nguồn.

Không đặt nghiệp vụ riêng của một module trong `core` hoặc `shared`.
