import 'models/asset.dart';
import 'models/asset_transaction.dart';
import 'models/goal.dart';

// DỮ LIỆU MẪU để dựng giao diện trước khi nối Firestore.
// Khi có repository thật (TV2), thay các danh sách này bằng dữ liệu
// đọc từ `users/{uid}/...` rồi xóa file này.

final _now = DateTime.now();
DateTime _daysAgo(int days) => _now.subtract(Duration(days: days));

final List<Asset> mockAssets = [
  Asset(
    id: 'a1',
    name: 'Tiết kiệm Vietcombank 12 tháng',
    type: AssetType.savings,
    value: 120000000,
    updatedAt: _daysAgo(3),
    note: 'Lãi suất 4,8%/năm, đáo hạn tháng 6',
  ),
  Asset(
    id: 'a2',
    name: 'Vàng SJC',
    type: AssetType.gold,
    value: 168000000,
    updatedAt: _daysAgo(1),
    note: '2 lượng',
  ),
  Asset(
    id: 'a3',
    name: 'Quỹ ETF VN30',
    type: AssetType.stock,
    value: 45500000,
    updatedAt: _daysAgo(2),
  ),
  Asset(
    id: 'a4',
    name: 'Tiền mặt',
    type: AssetType.cash,
    value: 8500000,
    updatedAt: _daysAgo(0),
  ),
  Asset(
    id: 'a5',
    name: 'Bitcoin',
    type: AssetType.crypto,
    value: 15200000,
    updatedAt: _daysAgo(5),
  ),
  Asset(
    id: 'a6',
    name: 'Tiết kiệm online TPBank',
    type: AssetType.savings,
    value: 30000000,
    updatedAt: _daysAgo(9),
  ),
];

final List<AssetTransaction> mockTransactions = [
  AssetTransaction(
    id: 't1',
    assetName: 'Tiền mặt',
    type: TransactionType.deposit,
    amount: 12000000,
    date: _daysAgo(0),
    note: 'Lương tháng',
  ),
  AssetTransaction(
    id: 't2',
    assetName: 'Vàng SJC',
    type: TransactionType.deposit,
    amount: 8400000,
    date: _daysAgo(1),
    note: 'Mua thêm 1 chỉ',
  ),
  AssetTransaction(
    id: 't3',
    assetName: 'Tiền mặt',
    type: TransactionType.withdraw,
    amount: 3500000,
    date: _daysAgo(2),
    note: 'Đóng học phí',
  ),
  AssetTransaction(
    id: 't4',
    assetName: 'Quỹ ETF VN30',
    type: TransactionType.deposit,
    amount: 5000000,
    date: _daysAgo(4),
  ),
  AssetTransaction(
    id: 't5',
    assetName: 'Tiết kiệm online TPBank',
    type: TransactionType.deposit,
    amount: 10000000,
    date: _daysAgo(9),
  ),
  AssetTransaction(
    id: 't6',
    assetName: 'Bitcoin',
    type: TransactionType.withdraw,
    amount: 2000000,
    date: _daysAgo(16),
    note: 'Chốt lời một phần',
  ),
  AssetTransaction(
    id: 't7',
    assetName: 'Tiết kiệm Vietcombank 12 tháng',
    type: TransactionType.deposit,
    amount: 20000000,
    date: _daysAgo(34),
  ),
];

final List<Goal> mockGoals = [
  Goal(
    id: 'g1',
    name: 'Mua xe máy',
    target: 50000000,
    saved: 32000000,
    deadline: DateTime(_now.year + 1, 6, 30),
  ),
  Goal(
    id: 'g2',
    name: 'Du lịch Nhật Bản',
    target: 40000000,
    saved: 12500000,
    deadline: DateTime(_now.year + 1, 3, 1),
  ),
  const Goal(
    id: 'g3',
    name: 'Quỹ dự phòng 6 tháng',
    target: 60000000,
    saved: 60000000,
  ),
  Goal(
    id: 'g4',
    name: 'Mua nhà',
    target: 1500000000,
    saved: 310000000,
    deadline: DateTime(_now.year + 5, 12, 31),
  ),
];
