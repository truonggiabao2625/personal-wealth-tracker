import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/report.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';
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

    var totalProfit = 0;
    var totalInvested = 0;
    for (final item in items) {
      totalProfit += item.profit;
      totalInvested += item.invested;
    }
    final totalRate = totalInvested > 0 ? totalProfit / totalInvested : null;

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
                        Text(
                          formatSignedVnd(totalProfit),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: appColors.forAmount(totalProfit),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (totalRate != null)
                    _RateBadge(
                      text: formatSignedPercent(totalRate),
                      color: appColors.forAmount(totalProfit),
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
            title: Text(
              item.asset.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(t.principalShort(formatVnd(item.invested))),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatSignedVnd(item.profit),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: appColors.forAmount(item.profit),
                  ),
                ),
                if (item.rate != null)
                  Text(
                    formatSignedPercent(item.rate!),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: appColors.forAmount(item.profit),
                    ),
                  ),
              ],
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
