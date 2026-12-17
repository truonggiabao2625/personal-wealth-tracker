import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import 'skeleton.dart';

/// Phần giống nhau của các màn hình đọc dữ liệu Firestore.
///
/// Firestore trả dữ liệu dạng `Stream`: mỗi khi dữ liệu đổi, app tự nhận bản
/// mới. Mixin này lo việc đăng ký nghe, vẽ lại màn hình khi có dữ liệu, báo
/// lỗi kèm nút Thử lại, và hủy đăng ký khi đóng màn.
///
/// Cách dùng: viết [listenToData], trong đó gọi [listen] cho từng nguồn:
/// ```dart
/// void listenToData() {
///   listen(assetRepository.watchAll(), (data) => _assets = data);
/// }
/// ```
mixin LiveDataMixin<T extends StatefulWidget> on State<T> {
  final _subscriptions = <StreamSubscription<Object?>>[];

  /// true khi một nguồn dữ liệu chính bị lỗi.
  bool loadFailed = false;

  /// Màn hình khai báo các nguồn dữ liệu cần nghe ở đây.
  void listenToData();

  /// Nghe một nguồn dữ liệu. [onData] chỉ cần gán biến, không cần `setState`.
  ///
  /// Mặc định nguồn bị lỗi thì cả màn hiện thông báo lỗi. Nguồn phụ (thiếu
  /// vẫn dùng được màn hình) thì truyền [onError] để tự xử lý.
  void listen<D>(
    Stream<D> stream,
    void Function(D data) onData, {
    VoidCallback? onError,
  }) {
    final subscription = stream.listen(
      (data) => setState(() => onData(data)),
      onError: (_) => setState(onError ?? () => loadFailed = true),
    );
    _subscriptions.add(subscription);
  }

  @override
  void initState() {
    super.initState();
    listenToData();
  }

  @override
  void dispose() {
    _cancelAll();
    super.dispose();
  }

  void _cancelAll() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  /// Bỏ các đăng ký cũ và đăng ký lại từ đầu.
  void reload() {
    _cancelAll();
    setState(() => loadFailed = false);
    listenToData();
  }

  /// Dùng khi người dùng kéo xuống để làm mới.
  Future<void> refresh() async {
    HapticFeedback.lightImpact();
    reload();
    // Dữ liệu thường có ngay; giữ vòng xoay một chút để người dùng thấy.
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  /// Nội dung hiện khi chưa có dữ liệu: báo lỗi, hoặc khung chờ [skeleton].
  Widget loadingOrError([Widget skeleton = const SkeletonList()]) =>
      loadFailed ? LoadErrorView(onRetry: reload) : skeleton;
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
            Text(t.loadFailedTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              t.loadFailedMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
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
