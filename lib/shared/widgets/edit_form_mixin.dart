import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/firestore_helpers.dart';
import 'form_helpers.dart';
import 'page_list.dart';

/// Phần giống nhau của ba màn thêm/sửa (tài sản, giao dịch, mục tiêu):
/// kiểm tra ô nhập, lưu, xóa, và hỏi lại khi thoát mà chưa lưu.
mixin EditFormMixin<T extends StatefulWidget> on State<T> {
  final _formKey = GlobalKey<FormState>();

  /// Đang gửi lên Firestore: khóa các nút để không bấm hai lần.
  bool saving = false;

  /// Đã sửa gì đó mà chưa lưu.
  bool _dirty = false;

  /// Đã lưu xong hoặc đã đồng ý bỏ thay đổi, được phép thoát.
  bool _canLeave = false;

  /// Gọi mỗi khi người dùng đổi một ô nhập.
  void markDirty() => setState(() => _dirty = true);

  /// true nếu mọi ô đều hợp lệ và không có lệnh lưu nào đang chạy.
  bool readyToSave() => !saving && _formKey.currentState!.validate();

  /// Chạy lệnh lưu hoặc xóa [write]. Thành công thì báo [message] và đóng
  /// màn; lỗi thì báo lỗi và ở lại để người dùng thử lại.
  Future<void> submit(Future<bool> Function() write, String message) async {
    setState(() => saving = true);
    try {
      final synced = await write();
      if (!mounted) return;
      _canLeave = true;
      showSaved(context, message, synced: synced);
      context.pop();
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      showError(context, e.message);
    }
  }

  Future<void> _askBeforeLeaving() async {
    final leave = await confirmDiscardChanges(context);
    if (!mounted || !leave) return;
    setState(() => _canLeave = true);
    context.pop();
  }

  /// Khung màn hình: tiêu đề, nút xóa (khi có [deleteLabel]), các ô nhập
  /// [children] và nút lưu ở đáy.
  Widget buildForm({
    required String title,
    required String saveLabel,
    required VoidCallback onSave,
    required List<Widget> children,
    String? deleteLabel,
    VoidCallback? onDelete,
  }) {
    return PopScope(
      canPop: _canLeave || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askBeforeLeaving();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (deleteLabel != null)
              IconButton(
                tooltip: deleteLabel,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: saving ? null : onDelete,
              ),
          ],
        ),
        bottomNavigationBar: BottomSaveBar(
          label: saveLabel,
          onSave: onSave,
          loading: saving,
        ),
        body: Form(
          key: _formKey,
          child: PageList(
            padding: const EdgeInsets.all(16),
            maxWidth: 600,
            children: children,
          ),
        ),
      ),
    );
  }
}
