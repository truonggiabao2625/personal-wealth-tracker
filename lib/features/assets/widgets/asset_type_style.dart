import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/asset.dart';

/// Icon và màu cho từng loại tài sản (CN13). Màu lấy từ bảng màu biểu đồ
/// trong theme nên mọi màn (Tài sản, Tổng quan) hiển thị thống nhất.
extension AssetTypeStyle on AssetType {
  IconData get icon {
    switch (this) {
      case AssetType.cash:
        return Icons.payments_rounded;
      case AssetType.savings:
        return Icons.savings_rounded;
      case AssetType.gold:
        return Icons.diamond_rounded;
      case AssetType.stock:
        return Icons.show_chart_rounded;
      case AssetType.crypto:
        return Icons.currency_bitcoin_rounded;
      case AssetType.realEstate:
        return Icons.home_work_rounded;
      case AssetType.other:
        return Icons.category_rounded;
    }
  }

  Color color(BuildContext context) => AppColors.of(context).chartColor(index);
}

/// Ô vuông bo góc chứa icon loại tài sản, nền là màu loại nhạt.
class AssetTypeIcon extends StatelessWidget {
  const AssetTypeIcon({super.key, required this.type, this.size = 44});

  final AssetType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = type.color(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(type.icon, color: color, size: size * 0.52),
    );
  }
}
