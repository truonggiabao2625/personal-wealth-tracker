import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/models/csv_export.dart';
import '../../../data/models/goal.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/goal_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../l10n/l10n.dart';

/// Xuất tài sản, giao dịch và mục tiêu ra 3 file CSV rồi mở bảng chia sẻ
/// của điện thoại (lưu vào Drive, gửi Zalo, Gmail...).
class ExportTile extends StatefulWidget {
  const ExportTile({super.key});

  @override
  State<ExportTile> createState() => _ExportTileState();
}

class _ExportTileState extends State<ExportTile> {
  bool _busy = false;

  Future<void> _export() async {
    HapticFeedback.selectionClick();
    setState(() => _busy = true);
    final box = context.findRenderObject() as RenderBox?;
    try {
      final (assets, transactions, goals) = await (
        assetRepository.watchAll().first,
        transactionRepository.watchAll().first,
        goalRepository.watchAll().first,
      ).wait.timeout(const Duration(seconds: 15));
      if (assets.isEmpty && transactions.isEmpty && goals.isEmpty) {
        if (mounted) showError(context, t.exportNoData);
        return;
      }
      final stamp = DateFormat('yyyyMMdd').format(DateTime.now());
      XFile csv(String content) =>
          XFile.fromData(utf8.encode(content), mimeType: 'text/csv');
      await SharePlus.instance.share(
        ShareParams(
          subject: t.exportSubject(stamp),
          files: [
            csv(assetsCsv(assets)),
            csv(transactionsCsv(transactions)),
            csv(goalsCsv(linkGoalsToAssets(goals, assets))),
          ],
          fileNameOverrides: [
            '${t.exportFileAssets}_$stamp.csv',
            '${t.exportFileTransactions}_$stamp.csv',
            '${t.exportFileGoals}_$stamp.csv',
          ],
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } on DataFailure catch (e) {
      if (mounted) showError(context, e.message);
    } catch (_) {
      if (mounted) {
        showError(context, t.exportFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.file_download_outlined),
      title: Text(t.exportTitle),
      subtitle: Text(t.exportSubtitle),
      trailing: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.ios_share_rounded),
      onTap: _busy ? null : _export,
    );
  }
}
