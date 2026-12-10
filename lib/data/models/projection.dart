/// Kết quả dự phóng lãi kép sau một số năm.
class ProjectionYear {
  const ProjectionYear({
    required this.year,
    required this.contributed,
    required this.balance,
  });

  /// Năm thứ mấy (1, 2, ...).
  final int year;

  /// Tổng tiền gốc đã bỏ vào: số ban đầu cộng các lần gửi hằng tháng.
  final int contributed;

  /// Số tiền có được cuối năm đó (gốc + lãi).
  final int balance;

  /// Tiền lãi = số tiền cuối kỳ trừ tiền gốc.
  int get interest => balance - contributed;
}

/// Dự phóng lãi kép, ghép lãi hằng tháng.
///
/// Bắt đầu với [initial], mỗi tháng tiền lãi theo [annualRate] / 12
/// được cộng vào, rồi gửi thêm [monthly] vào cuối tháng.
/// [annualRate] là lãi suất năm dạng thập phân, vd. 0.06 là 6%/năm.
/// Trả về kết quả cuối mỗi năm, từ năm 1 đến năm [years].
List<ProjectionYear> compoundProjection({
  required int initial,
  required int monthly,
  required double annualRate,
  required int years,
}) {
  final monthlyRate = annualRate / 12;
  var balance = initial.toDouble();
  var contributed = initial;
  final result = <ProjectionYear>[];
  for (var year = 1; year <= years; year++) {
    for (var m = 0; m < 12; m++) {
      balance = balance * (1 + monthlyRate) + monthly;
      contributed += monthly;
    }
    result.add(
      ProjectionYear(
        year: year,
        contributed: contributed,
        balance: balance.round(),
      ),
    );
  }
  return result;
}
