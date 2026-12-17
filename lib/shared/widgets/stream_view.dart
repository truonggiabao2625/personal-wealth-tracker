import 'package:flutter/material.dart';

import 'skeleton.dart';
import '../../l10n/l10n.dart';

/// Hiển thị dữ liệu từ một [Stream] Firestore: đang tải thì hiện khung chờ,
/// lỗi thì hiện thông báo, có dữ liệu thì gọi [builder].
///
/// [create] (vd. `goalRepository.watchAll`) chỉ được gọi khi mở màn hình và
/// khi bấm "Thử lại", không gọi lại ở mỗi lần build.
class StreamView<T> extends StatefulWidget {
  const StreamView({
    super.key,
    required this.create,
    required this.builder,
    this.title,
    this.onRetry,
  });

  final Stream<T> Function() create;
  final Widget Function(BuildContext context, T data) builder;

  /// Nếu có, lúc đang tải/lỗi vẫn hiện thanh tiêu đề với chữ này
  /// (dùng khi [builder] trả về cả một Scaffold).
  final String? title;

  /// Gọi thêm khi bấm "Thử lại", để màn hình tải lại các nguồn dữ liệu phụ.
  final VoidCallback? onRetry;

  @override
  State<StreamView<T>> createState() => _StreamViewState<T>();
}

class _StreamViewState<T> extends State<StreamView<T>> {
  late Stream<T> _stream = widget.create();

  void _retry() {
    setState(() => _stream = widget.create());
    widget.onRetry?.call();
  }

  Widget _wrap(Widget child) {
    final title = widget.title;
    if (title == null) return child;
    return Scaffold(appBar: AppBar(title: Text(title)), body: child);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      // Key mới để bỏ lỗi cũ khi thử lại.
      key: ObjectKey(_stream),
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _wrap(LoadErrorView(onRetry: _retry));
        }
        final data = snapshot.data;
        if (data == null) {
          return _wrap(const SkeletonList());
        }
        return widget.builder(context, data);
      },
    );
  }
}

/// Thông báo không tải được dữ liệu, kèm nút thử lại.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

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
              t.loadFailedTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              t.loadFailedMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(t.retry),
            ),
          ],
        ),
      ),
    );
  }
}
