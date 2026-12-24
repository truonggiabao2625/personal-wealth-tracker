import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/report.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/name_amount_row.dart';
import '../../assets/widgets/asset_type_style.dart';

/// Lãi/lỗ của từng tài sản so với tiền gốc đã bỏ vào.
class ProfitCard extends StatelessWidget {
  const ProfitCard({super.key, required this.items});

  final List<AssetProfit> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);

    if (items.isEmpty) {
      return Card(
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: t.noAssetsYet,
          message: t.addAssetsForProfit,
        ),
      );
    }

    final total = totalProfitOf(items);

    return DividedCard(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.totalProfitLoss,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatSignedVnd(total.profit),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: appColors.forAmount(total.profit),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (total.rate != null)
                    _RateBadge(
                      text: formatSignedPercent(total.rate!),
                      color: appColors.forAmount(total.profit),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                t.profitExplain,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        for (final item in items)
          ListTile(
            leading: AssetTypeIcon(type: item.asset.type),
            title: NameAmountRow(
              name: Text(
                item.asset.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              amount: Text(
                formatSignedVnd(item.profit),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: appColors.forAmount(item.profit),
                ),
              ),
            ),
            subtitle: NameAmountRow(
              name: Text(t.principalShort(formatVnd(item.invested))),
              amount: item.rate == null
                  ? null
                  : Text(
                      formatSignedPercent(item.rate!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: appColors.forAmount(item.profit),
                      ),
                    ),
            ),
          ),
      ],
    );
  }
}

/// Khung nhỏ hiện tỷ lệ lãi/lỗ, vd. "+12,5%".
class _RateBadge extends StatelessWidget {
  const _RateBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
