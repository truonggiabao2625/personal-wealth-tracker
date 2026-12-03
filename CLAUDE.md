# FinVault – hướng dẫn cho Claude

## Bối cảnh
FinVault – app quản lý tài sản tích lũy cá nhân, đồ án môn Lập trình di động, nhóm 4 người.
- Chỉ build Android. applicationId `io.github.truonggiabao2625.finvault` — không được đổi.
- Firebase: Auth (Email/Password, Google) + Cloud Firestore. Dữ liệu người dùng nằm dưới `users/{uid}/...`; rules chỉ cho chủ tài khoản đọc/ghi.
- Điều hướng: go_router trong `lib/core/router/app_router.dart`, 4 tab dùng `StatefulShellRoute.indexedStack`.
- Hiển thị tiền luôn dùng `formatVnd` trong `lib/core/utils/formatters.dart`.

## Phân công thư mục
- TV1 (trưởng nhóm): `features/auth`, `core/`, router
- TV2: `data/`, `features/assets`, `features/transactions`
- TV3: `features/dashboard`, `features/goals`
- TV4: `features/market`, phần tiện ích trong `features/settings`

Không sửa thư mục ngoài phạm vi task nếu không được yêu cầu rõ. Khi sửa file dùng chung (`core/`, `shared/`, `pubspec.yaml`), ghi rõ trong phần tóm tắt.

## Quy ước code
- Mọi chữ trên giao diện bằng tiếng Việt. Dùng Material 3, lấy màu từ theme, không hardcode màu.
- Trong `lib/` dùng import tương đối. Đầu mỗi lớp màn hình/chức năng có comment tiếng Việt ghi số chức năng (CNxx).
- Code đơn giản, dễ đọc với sinh viên. Không thêm thư viện quản lý state hay kiến trúc phức tạp.
- Muốn thêm package thì hỏi trước, rồi thêm bằng `flutter pub add`.
- Không sửa `lib/firebase_options.dart`, `firebase.json`, `android/app/google-services.json`, và không sửa `android/` nếu task không yêu cầu.
- Không bao giờ tạo hoặc commit file khóa ký: `*.jks`, `*.keystore`, `android/key.properties`.

## Kiểm tra trước khi báo xong
- `flutter analyze` không có lỗi và không có warning mới.
- `flutter test` pass hết. Chỉ unit test code thuần Dart; không viết test dựng cả app, vì cần Firebase.

## Git
- `main` lúc nào cũng phải chạy được. Làm trên nhánh `feature/<ten>` hoặc `fix/<ten>`.
- Không commit, không push khi chưa được yêu cầu.
