import 'package:flutter/material.dart';

/// true khi người dùng để chữ điện thoại to hơn 1,3 lần: những dòng xếp
/// ngang cần chuyển sang xếp dọc cho đủ chỗ.
bool isBigText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

/// Một dòng có tên bên trái và số tiền bên phải, dùng chung cho các danh sách.
/// Chữ to thì số tiền xuống dòng dưới, để tên không bị che mất.
class NameAmountRow extends StatelessWidget {
  const NameAmountRow({super.key, required this.name, this.amount});

  final Widget name;

  /// Để trống thì chỉ hiện [name].
  final Widget? amount;

  @override
  Widget build(BuildContext context) {
    final amount = this.amount;
    if (amount == null) return name;
    if (isBigText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [name, amount],
      );
    }
    return Row(
      children: [
        Expanded(child: name),
        const SizedBox(width: 8),
        amount,
      ],
    );
  }
}
