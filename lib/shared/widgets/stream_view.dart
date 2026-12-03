import 'package:flutter/material.dart';

/// Hiển thị dữ liệu từ một [Stream] Firestore: đang tải thì hiện vòng quay,
/// lỗi thì hiện thông báo, có dữ liệu thì gọi [builder].
///
/// Lưu ý: tạo stream một lần trong `initState` rồi truyền vào đây, đừng
/// gọi `repository.watchAll()` ngay trong `build` (mỗi lần build sẽ đăng ký
/// lại từ đầu).
class StreamView<T> extends StatelessWidget {
  const StreamView({
    super.key,
    required this.stream,
    required this.builder,
    this.title,
  });

  final Stream<T> stream;
  final Widget Function(BuildContext context, T data) builder;

  /// Nếu có, lúc đang tải/lỗi vẫn hiện thanh tiêu đề với chữ này
  /// (dùng khi [builder] trả về cả một Scaffold).
  final String? title;

  Widget _wrap(Widget child) {
    final t = title;
    if (t == null) return child;
    return Scaffold(appBar: AppBar(title: Text(t)), body: child);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _wrap(const LoadErrorView());
        }
        final data = snapshot.data;
        if (data == null) {
          return _wrap(const Center(child: CircularProgressIndicator()));
        }
        return builder(context, data);
      },
    );
  }
}

/// Thông báo không tải được dữ liệu.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Không tải được dữ liệu',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Kiểm tra kết nối Internet rồi mở lại màn hình này.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
