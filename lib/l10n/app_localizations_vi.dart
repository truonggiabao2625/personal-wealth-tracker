// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get languageSystem => 'Theo điện thoại';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get today => 'Hôm nay';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String pleaseEnter(String field) {
    return 'Vui lòng nhập $field';
  }

  @override
  String get pleaseEnterAmount => 'Vui lòng nhập số tiền';

  @override
  String get amountMustBePositive => 'Số tiền phải lớn hơn 0';

  @override
  String get errSessionExpired =>
      'Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.';

  @override
  String get errPermissionDenied =>
      'Bạn không có quyền với dữ liệu này. Thử đăng nhập lại.';

  @override
  String get errNoConnection =>
      'Không kết nối được máy chủ. Kiểm tra Internet rồi thử lại.';

  @override
  String get errNotFound => 'Dữ liệu không còn tồn tại, có thể đã bị xóa.';

  @override
  String get errOverloaded => 'Hệ thống đang quá tải. Vui lòng thử lại sau.';

  @override
  String get errSaveFailed => 'Đã có lỗi khi lưu dữ liệu. Vui lòng thử lại.';

  @override
  String get willSyncLater => 'Sẽ đồng bộ khi có mạng.';

  @override
  String get loadFailedTitle => 'Không tải được dữ liệu';

  @override
  String get loadFailedMessage => 'Kiểm tra kết nối Internet rồi bấm Thử lại.';

  @override
  String get deleteQuestion => 'Xóa?';

  @override
  String deleteConfirm(String item) {
    return 'Xóa \"$item\"? Không thể hoàn tác.';
  }

  @override
  String get cancel => 'Hủy';

  @override
  String get delete => 'Xóa';

  @override
  String get discardTitle => 'Bỏ thay đổi?';

  @override
  String get discardMessage =>
      'Thông tin bạn vừa nhập chưa được lưu. Bạn có chắc muốn thoát?';

  @override
  String get stay => 'Ở lại';

  @override
  String get leave => 'Thoát';

  @override
  String get pickDate => 'Chọn ngày';

  @override
  String get choose => 'Chọn';

  @override
  String get dateLabel => 'Ngày';

  @override
  String get dateInvalid => 'Ngày không hợp lệ';

  @override
  String get dateOutOfRange => 'Ngày nằm ngoài phạm vi';

  @override
  String get notSelected => 'Chưa chọn';

  @override
  String get clearDate => 'Bỏ chọn ngày';

  @override
  String get navDashboard => 'Tổng quan';

  @override
  String get navAssets => 'Tài sản';

  @override
  String get navGoals => 'Mục tiêu';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get assetType_cash => 'Tiền mặt';

  @override
  String get assetType_savings => 'Tiết kiệm';

  @override
  String get assetType_gold => 'Vàng';

  @override
  String get assetType_stock => 'Chứng khoán';

  @override
  String get assetType_crypto => 'Tiền số';

  @override
  String get assetType_realEstate => 'Bất động sản';

  @override
  String get assetType_other => 'Khác';

  @override
  String get txDeposit => 'Nạp thêm';

  @override
  String get txWithdraw => 'Rút ra';

  @override
  String get txAdjust => 'Điều chỉnh giá';

  @override
  String get themeSystem => 'Theo điện thoại';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String reminderLabel(int day, String time) {
    return 'Ngày $day hằng tháng, $time';
  }

  @override
  String get errPriceUnreadable => 'Dữ liệu giá nhận về không đọc được.';

  @override
  String get errPriceBusy =>
      'Nguồn giá đang bận. Vui lòng thử lại sau ít phút.';

  @override
  String get notifChannelName => 'Nhắc tích lũy';

  @override
  String get notifChannelDesc => 'Nhắc cập nhật tài sản và tích lũy hằng tháng';

  @override
  String get notifTitle => 'Đến ngày tích lũy rồi';

  @override
  String get notifBody =>
      'Mở FinVault để ghi khoản tích lũy tháng này và cập nhật giá trị tài sản.';

  @override
  String get pleaseEnterName => 'Vui lòng nhập họ tên';

  @override
  String get pleaseEnterEmail => 'Vui lòng nhập email';

  @override
  String get emailInvalid => 'Email không hợp lệ';

  @override
  String get pleaseEnterPassword => 'Vui lòng nhập mật khẩu';

  @override
  String get passwordTooShort => 'Mật khẩu phải có ít nhất 6 ký tự';

  @override
  String get pleaseRepeatPassword => 'Vui lòng nhập lại mật khẩu';

  @override
  String get passwordMismatch => 'Mật khẩu nhập lại không khớp';

  @override
  String get adjustNote => 'Cập nhật giá trị';

  @override
  String get errProfileNotSaved =>
      'Đã tạo tài khoản nhưng chưa lưu được hồ sơ. Vui lòng thử lại sau.';

  @override
  String get errCurrentPasswordWrong => 'Mật khẩu hiện tại không đúng.';

  @override
  String get errPasswordWrong => 'Mật khẩu không đúng.';

  @override
  String get errGoogleAccountMismatch =>
      'Tài khoản Google vừa chọn không phải tài khoản đang đăng nhập.';

  @override
  String get errGoogleNotConfigured =>
      'Đăng nhập Google chưa được cấu hình cho ứng dụng này.';

  @override
  String get errGoogleInterrupted =>
      'Đăng nhập Google bị gián đoạn. Vui lòng thử lại.';

  @override
  String get errGooglePickerUnavailable =>
      'Không mở được hộp chọn tài khoản Google trên máy này.';

  @override
  String get errGoogleFailed =>
      'Không đăng nhập được bằng Google. Vui lòng thử lại.';

  @override
  String get errEmailInvalid => 'Email không hợp lệ.';

  @override
  String get errWrongCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get errEmailInUse => 'Email này đã được đăng ký.';

  @override
  String get errWeakPassword => 'Mật khẩu quá yếu, cần ít nhất 6 ký tự.';

  @override
  String get errTooManyRequests =>
      'Bạn thử quá nhiều lần. Vui lòng đợi một lúc rồi thử lại.';

  @override
  String get errRequiresRecentLogin =>
      'Vui lòng đăng xuất, đăng nhập lại rồi thử lần nữa.';

  @override
  String get errNoNetwork =>
      'Không có kết nối mạng. Kiểm tra Internet rồi thử lại.';

  @override
  String get errUserDisabled => 'Tài khoản này đã bị khóa.';

  @override
  String get errProviderDisabled =>
      'Cách đăng nhập này chưa được bật. Vui lòng liên hệ hỗ trợ.';

  @override
  String get errGeneric => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get errUseEmailPassword =>
      'Email này đã đăng ký bằng mật khẩu. Hãy đăng nhập bằng email và mật khẩu.';

  @override
  String get resetSent =>
      'Nếu email đã đăng ký, bạn sẽ nhận được thư đặt lại mật khẩu. Kiểm tra cả mục Spam.';

  @override
  String get forgotSubtitle =>
      'Nhập email bạn đã đăng ký. Chúng tôi sẽ gửi đường dẫn để bạn đặt mật khẩu mới.';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get sendResetEmail => 'Gửi thư đặt lại';

  @override
  String get email => 'Email';

  @override
  String get welcomeBack => 'Chào mừng trở lại';

  @override
  String get loginSubtitle => 'Đăng nhập để tiếp tục quản lý tài sản của bạn.';

  @override
  String get password => 'Mật khẩu';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get noAccount => 'Chưa có tài khoản?';

  @override
  String get registerNow => 'Đăng ký ngay';

  @override
  String get createAccount => 'Tạo tài khoản';

  @override
  String get registerSubtitle =>
      'Bắt đầu theo dõi tài sản tích lũy của bạn chỉ trong một phút.';

  @override
  String get fullName => 'Họ tên';

  @override
  String get atLeast6Chars => 'Ít nhất 6 ký tự';

  @override
  String get repeatPassword => 'Nhập lại mật khẩu';

  @override
  String get or => 'hoặc';

  @override
  String get continueWithGoogle => 'Tiếp tục với Google';

  @override
  String get showPassword => 'Hiện mật khẩu';

  @override
  String get hidePassword => 'Ẩn mật khẩu';

  @override
  String get signOutQuestion => 'Đăng xuất?';

  @override
  String get signOutMessage => 'Bạn sẽ cần đăng nhập lại để dùng ứng dụng.';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get appearance => 'Giao diện';

  @override
  String get sectionReminders => 'Nhắc nhở';

  @override
  String get sectionData => 'Dữ liệu';

  @override
  String get sectionInfo => 'Thông tin';

  @override
  String get privacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String get contactSupport => 'Liên hệ hỗ trợ';

  @override
  String get sectionAccount => 'Tài khoản';

  @override
  String get changeDisplayName => 'Đổi tên hiển thị';

  @override
  String get noName => 'Chưa đặt tên';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get deleteAccountSubtitle =>
      'Xóa vĩnh viễn tài khoản và toàn bộ dữ liệu';

  @override
  String get emailVerified => 'Đã xác thực email';

  @override
  String get themeTileTitle => 'Giao diện sáng/tối';

  @override
  String get nameChanged => 'Đã đổi tên hiển thị';

  @override
  String get save => 'Lưu';

  @override
  String get passwordChanged => 'Đã đổi mật khẩu';

  @override
  String get currentPassword => 'Mật khẩu hiện tại';

  @override
  String get pleaseEnterCurrentPassword => 'Vui lòng nhập mật khẩu hiện tại';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String get newPasswordSame => 'Mật khẩu mới phải khác mật khẩu hiện tại';

  @override
  String get repeatNewPassword => 'Nhập lại mật khẩu mới';

  @override
  String get accountDeleted => 'Đã xóa tài khoản và toàn bộ dữ liệu.';

  @override
  String get deleteAccountQuestion => 'Xóa tài khoản?';

  @override
  String get deleteAccountWarning =>
      'Toàn bộ tài sản, giao dịch, mục tiêu và lịch sử tài sản của bạn sẽ bị xóa vĩnh viễn, không thể khôi phục.';

  @override
  String get deleteAccountGoogleHint =>
      'Bấm \"Xóa vĩnh viễn\" rồi chọn lại tài khoản Google của bạn để xác nhận.';

  @override
  String get enterPasswordToConfirm => 'Nhập mật khẩu để xác nhận';

  @override
  String get deleteForever => 'Xóa vĩnh viễn';

  @override
  String get exportNoData => 'Chưa có dữ liệu nào để xuất.';

  @override
  String exportSubject(String date) {
    return 'Dữ liệu FinVault $date';
  }

  @override
  String get exportFileAssets => 'finvault_tai_san';

  @override
  String get exportFileTransactions => 'finvault_giao_dich';

  @override
  String get exportFileGoals => 'finvault_muc_tieu';

  @override
  String get exportFailed => 'Chưa xuất được dữ liệu. Vui lòng thử lại.';

  @override
  String get exportTitle => 'Xuất dữ liệu ra CSV';

  @override
  String get exportSubtitle => 'Tài sản, giao dịch, mục tiêu';

  @override
  String get reminderOff => 'Đã tắt nhắc tích lũy';

  @override
  String reminderWillRemind(String when) {
    return 'Sẽ nhắc $when';
  }

  @override
  String get notifPermissionDenied =>
      'FinVault chưa được phép gửi thông báo. Hãy bật trong Cài đặt điện thoại → Ứng dụng → FinVault → Thông báo.';

  @override
  String get reminderTitle => 'Nhắc tích lũy hằng tháng';

  @override
  String get reminderIsOff => 'Đang tắt';

  @override
  String get reminderTime => 'Giờ nhắc';

  @override
  String get reminderSchedule => 'Lịch nhắc tích lũy';

  @override
  String get dayOfMonth => 'Ngày trong tháng';

  @override
  String dayN(int day) {
    return 'Ngày $day';
  }

  @override
  String get dayRangeHint => 'Chỉ có ngày 1–28 để tháng nào cũng nhắc được.';

  @override
  String get csvName => 'Tên';

  @override
  String get csvType => 'Loại';

  @override
  String get csvValue => 'Giá trị (đồng)';

  @override
  String get csvUpdated => 'Cập nhật';

  @override
  String get csvNote => 'Ghi chú';

  @override
  String get csvDate => 'Ngày';

  @override
  String get csvAsset => 'Tài sản';

  @override
  String get csvAmount => 'Số tiền (đồng)';

  @override
  String get csvSigned => 'Có dấu (đồng)';

  @override
  String get csvTarget => 'Cần (đồng)';

  @override
  String get csvSaved => 'Đã có (đồng)';

  @override
  String get csvProgress => 'Tiến độ (%)';

  @override
  String get csvDeadline => 'Hạn';

  @override
  String get valueHistory => 'Giá trị qua các lần thay đổi';

  @override
  String transactionsCount(int count) {
    return 'Giao dịch ($count)';
  }

  @override
  String get noTransactionsYet => 'Chưa có giao dịch nào';

  @override
  String get assetNoTxHint =>
      'Nạp thêm, rút ra hoặc sửa giá trị tài sản sẽ được ghi lại ở đây.';

  @override
  String get editAsset => 'Sửa tài sản';

  @override
  String updatedWhen(String when) {
    return 'Cập nhật $when';
  }

  @override
  String get currentValue => 'Giá trị hiện tại';

  @override
  String get principal => 'Tiền gốc';

  @override
  String get profitLoss => 'Lãi/lỗ';

  @override
  String get assetChartEmpty =>
      'Biểu đồ sẽ hiện khi tài sản có giao dịch hoặc được cập nhật giá trị.';

  @override
  String get now => 'Hiện tại';

  @override
  String get assetUpdated => 'Đã cập nhật tài sản';

  @override
  String get assetAdded => 'Đã thêm tài sản';

  @override
  String get addAsset => 'Thêm tài sản';

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get assetNameLower => 'tên tài sản';

  @override
  String get assetDeleted => 'Đã xóa tài sản và các giao dịch của nó';

  @override
  String get deleteAsset => 'Xóa tài sản';

  @override
  String get assetType => 'Loại tài sản';

  @override
  String get assetName => 'Tên tài sản';

  @override
  String get assetNameHint => 'Vd. Tiết kiệm Vietcombank';

  @override
  String get useGoldPrice => 'Tính theo giá vàng hôm nay';

  @override
  String get noteOptional => 'Ghi chú (không bắt buộc)';

  @override
  String get assetNoteHint => 'Vd. lãi suất, kỳ hạn, số lượng';

  @override
  String get sortValueDesc => 'Giá trị cao nhất';

  @override
  String get sortRecent => 'Mới cập nhật';

  @override
  String get sortNameAsc => 'Tên A–Z';

  @override
  String get searchAssetsHint => 'Tìm tài sản hoặc ghi chú...';

  @override
  String get goldAndRates => 'Giá vàng & tỷ giá';

  @override
  String get closeSearch => 'Đóng tìm kiếm';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get sort => 'Sắp xếp';

  @override
  String get totalValue => 'Tổng giá trị';

  @override
  String totalOfType(String type) {
    return 'Tổng $type';
  }

  @override
  String percentOfPortfolio(String percent) {
    return '$percent% danh mục';
  }

  @override
  String assetsCountSorted(int count, String sort) {
    return '$count tài sản · Sắp xếp: $sort';
  }

  @override
  String allCount(int count) {
    return 'Tất cả ($count)';
  }

  @override
  String get noAssetsYet => 'Chưa có tài sản nào';

  @override
  String get noMatchingAssets => 'Không tìm thấy tài sản phù hợp';

  @override
  String get noAssetsHint => 'Bấm \"Thêm tài sản\" để bắt đầu theo dõi.';

  @override
  String get noMatchHint => 'Thử đổi từ khóa hoặc xóa bộ lọc hiện tại.';

  @override
  String get viewAll => 'Xem tất cả';

  @override
  String profitLine(String amount) {
    return 'Lãi $amount';
  }

  @override
  String lossLine(String amount) {
    return 'Lỗ $amount';
  }

  @override
  String get goldPerTael => 'Giá vàng (mỗi lượng)';

  @override
  String get vcbRates => 'Tỷ giá Vietcombank';

  @override
  String get marketSourceNote =>
      'Nguồn: vang.today (giá vàng), Vietcombank (tỷ giá). Giá chỉ để tham khảo, có thể khác giá giao dịch thực tế. Kéo xuống để cập nhật.';

  @override
  String get priceLoadFailed => 'Chưa lấy được giá. Vui lòng thử lại.';

  @override
  String get retry => 'Thử lại';

  @override
  String get buyPrice => 'Mua vào';

  @override
  String get sellPrice => 'Bán ra';

  @override
  String get worldGold => 'Vàng thế giới';

  @override
  String get transferBuy => 'Mua CK';

  @override
  String get currencyConverter => 'Đổi ngoại tệ';

  @override
  String get amount => 'Số tiền';

  @override
  String get currency => 'Loại';

  @override
  String get approximately => 'Bằng khoảng';

  @override
  String get goldPriceLoadFailed => 'Chưa lấy được giá vàng.';

  @override
  String get noPriceData => 'Nguồn giá hiện không có dữ liệu.';

  @override
  String get goldType => 'Loại vàng';

  @override
  String get quantity => 'Số lượng';

  @override
  String get chiUnit => 'chỉ';

  @override
  String get taelToChi => '1 lượng = 10 chỉ';

  @override
  String buyPricePerTael(String price) {
    return 'Giá mua vào $price/lượng';
  }

  @override
  String get close => 'Đóng';

  @override
  String get useThisAmount => 'Dùng số này';

  @override
  String get goldSjcBar => 'Vàng miếng SJC';

  @override
  String get goldSjcRing => 'Nhẫn SJC 9999';

  @override
  String get goldDojiHcm => 'DOJI TP.HCM';

  @override
  String get goldDojiHn => 'DOJI Hà Nội';

  @override
  String get curUSD => 'Đô la Mỹ';

  @override
  String get curEUR => 'Euro';

  @override
  String get curJPY => 'Yên Nhật';

  @override
  String get curCNY => 'Nhân dân tệ';

  @override
  String get curKRW => 'Won Hàn Quốc';

  @override
  String get curGBP => 'Bảng Anh';

  @override
  String get curAUD => 'Đô la Úc';

  @override
  String get curSGD => 'Đô la Singapore';

  @override
  String get curTHB => 'Baht Thái';

  @override
  String maxWithdraw(String amount) {
    return 'Chỉ rút được tối đa $amount';
  }

  @override
  String get nothingToWithdraw => 'Tài sản không còn tiền để rút';

  @override
  String minDeposit(String amount) {
    return 'Cần nạp ít nhất $amount vì tài sản đã rút bớt sau đó';
  }

  @override
  String get transactionUpdated => 'Đã cập nhật giao dịch';

  @override
  String get transactionAdded => 'Đã thêm giao dịch';

  @override
  String get editTransaction => 'Sửa giao dịch';

  @override
  String get addTransaction => 'Thêm giao dịch';

  @override
  String get cantDeleteWithdrawn =>
      'Không xóa được: số tiền này đã được rút ra sau đó. Hãy xóa hoặc sửa giao dịch rút trước.';

  @override
  String get transactionDeleted => 'Đã xóa giao dịch';

  @override
  String get deleteTransaction => 'Xóa giao dịch';

  @override
  String get saveTransaction => 'Lưu giao dịch';

  @override
  String get noAssetsAddFirst =>
      'Hãy thêm một tài sản trước, rồi nạp hoặc rút tiền.';

  @override
  String get chooseAsset => 'Chọn tài sản';

  @override
  String get pleaseChooseAsset => 'Vui lòng chọn tài sản';

  @override
  String get transactionDate => 'Ngày giao dịch';

  @override
  String get transactionHistory => 'Lịch sử giao dịch';

  @override
  String get moneyInThisMonth => 'Tiền vào tháng này';

  @override
  String get moneyOutThisMonth => 'Tiền ra tháng này';

  @override
  String get netThisMonth => 'Chênh lệch tháng này';

  @override
  String get noMatchingTransactions => 'Chưa có giao dịch phù hợp';

  @override
  String get noTxHint => 'Bấm \"Thêm giao dịch\" để ghi lại dòng tiền.';

  @override
  String get assetsLoadFailed => 'Không tải được tài sản. Vui lòng thử lại.';

  @override
  String get edit => 'Sửa';

  @override
  String get editOrDeleteTransaction => 'Sửa hoặc xóa giao dịch';

  @override
  String get autoTxExplain =>
      'Giao dịch này được tạo tự động khi bạn sửa giá trị tài sản. Muốn thay đổi, hãy sửa giá trị trong mục Tài sản.';

  @override
  String get valueChangeTitle => 'Vì sao giá trị thay đổi?';

  @override
  String valueChangeRange(String from, String to) {
    return 'Từ $from thành $to';
  }

  @override
  String get reasonPriceUp => 'Giá lên';

  @override
  String get reasonPriceDown => 'Giá xuống';

  @override
  String get reasonPriceHint =>
      'Tính vào lãi/lỗ. Vd. giá vàng, cổ phiếu, lãi tiết kiệm';

  @override
  String get reasonMoneyIn => 'Vừa nạp thêm';

  @override
  String get reasonMoneyOut => 'Đã rút hoặc tiêu bớt';

  @override
  String get reasonMoneyHint => 'Tính là tiền vào/ra, không phải lãi/lỗ';

  @override
  String get reasonMistake => 'Nhập sai, sửa lại';

  @override
  String get reasonMistakeHint => 'Chỉ sửa số, không tính lãi/lỗ';

  @override
  String get notProfitAction => 'Không tính là lãi/lỗ';

  @override
  String get notProfitTitle => 'Không tính là lãi/lỗ?';

  @override
  String notProfitMessage(String amount) {
    return 'Chọn khi $amount này chỉ là do sửa số nhập sai. Giá trị tài sản giữ nguyên, dòng này sẽ bị xóa khỏi lịch sử.';
  }

  @override
  String get notProfitConfirm => 'Bỏ khỏi lãi/lỗ';

  @override
  String get notProfitDone => 'Đã bỏ khỏi lãi/lỗ';

  @override
  String get goalUpdated => 'Đã cập nhật mục tiêu';

  @override
  String get goalAdded => 'Đã thêm mục tiêu';

  @override
  String get editGoal => 'Sửa mục tiêu';

  @override
  String get addGoal => 'Thêm mục tiêu';

  @override
  String get goalNameLower => 'tên mục tiêu';

  @override
  String get goalDeleted => 'Đã xóa mục tiêu';

  @override
  String get previewEnterTarget => 'Nhập số tiền mục tiêu để xem gợi ý.';

  @override
  String get previewDone => 'Bạn đã tích lũy đủ cho mục tiêu này!';

  @override
  String previewOverdue(String amount) {
    return 'Hạn chót đã qua, còn thiếu $amount. Chọn hạn chót mới để biết mỗi tháng cần để dành bao nhiêu.';
  }

  @override
  String previewNoDeadline(String amount) {
    return 'Còn thiếu $amount. Chọn hạn chót để biết mỗi tháng cần để dành bao nhiêu.';
  }

  @override
  String previewMonthly(String amount, int months) {
    return 'Mỗi tháng cần để dành $amount trong $months tháng.';
  }

  @override
  String get deleteGoal => 'Xóa mục tiêu';

  @override
  String get goalName => 'Tên mục tiêu';

  @override
  String get goalNameHint => 'Vd. Mua xe máy';

  @override
  String get goalTarget => 'Số tiền mục tiêu';

  @override
  String get savedSoFar => 'Đã tích lũy được';

  @override
  String get linkedSavedHelper =>
      'Tự cập nhật theo giá trị tài sản mỗi khi bạn nạp, rút hoặc sửa giá.';

  @override
  String get deadlineOptional => 'Hạn chót (không bắt buộc)';

  @override
  String get noDeadline => 'Không đặt hạn';

  @override
  String get projectedProgress => 'Tiến độ dự kiến';

  @override
  String get linkAssetOptional => 'Góp từ tài sản (không bắt buộc)';

  @override
  String get noLinkManual => 'Không liên kết, tự nhập số tiền';

  @override
  String get noGoalsYet => 'Chưa có mục tiêu nào';

  @override
  String get noGoalsHint =>
      'Đặt mục tiêu để biết mỗi tháng cần để dành bao nhiêu.';

  @override
  String inProgressCount(int count) {
    return 'Đang thực hiện ($count)';
  }

  @override
  String completedCount(int count) {
    return 'Đã hoàn thành ($count)';
  }

  @override
  String get saved => 'Đã tích lũy';

  @override
  String ofTarget(String amount) {
    return 'trên $amount';
  }

  @override
  String goalsCompletedRatio(int done, int total) {
    return '$done/$total mục tiêu hoàn thành';
  }

  @override
  String deadlineOn(String date) {
    return 'Hạn chót $date';
  }

  @override
  String linkedToAsset(String name) {
    return 'Theo tài sản $name';
  }

  @override
  String get completed => 'Hoàn thành';

  @override
  String remainingAmount(String amount) {
    return 'Còn $amount';
  }

  @override
  String overdueHint(String amount) {
    return 'Đã quá hạn, còn thiếu $amount. Hãy dời hạn chót cho phù hợp.';
  }

  @override
  String missingAmount(String amount) {
    return 'Còn thiếu $amount';
  }

  @override
  String saveMonthlyToMeet(String amount, int months) {
    return 'Cần để dành $amount/tháng trong $months tháng để kịp hạn';
  }

  @override
  String get savingsReminders => 'Nhắc nhở tích lũy';

  @override
  String get remindersSubtitle =>
      'Theo dõi tiến độ mục tiêu và dòng tiền tháng này.';

  @override
  String get noNewReminders => 'Không có nhắc nhở mới';

  @override
  String get noActiveGoals => 'Chưa có mục tiêu nào đang thực hiện.';

  @override
  String get setMonthlyReminder => 'Đặt lịch nhắc hằng tháng';

  @override
  String get allocation => 'Phân bổ tài sản';

  @override
  String get goalsInProgress => 'Mục tiêu đang thực hiện';

  @override
  String get recentTransactions => 'Giao dịch gần đây';

  @override
  String get firstTxHint => 'Ghi lại lần nạp hoặc rút tiền đầu tiên.';

  @override
  String overdueShort(String amount) {
    return 'Đã quá hạn · còn thiếu $amount';
  }

  @override
  String shouldSaveMonthly(String amount) {
    return 'Nên để dành $amount/tháng';
  }

  @override
  String get goodMorning => 'Chào buổi sáng,';

  @override
  String get goodAfternoon => 'Chào buổi chiều,';

  @override
  String get goodEvening => 'Chào buổi tối,';

  @override
  String get there => 'bạn';

  @override
  String get remindersTooltip => 'Nhắc nhở & thông báo';

  @override
  String flowThisMonth(String amount) {
    return '$amount tháng này';
  }

  @override
  String get netWorth => 'Tổng tài sản';

  @override
  String get showAmounts => 'Hiện số tiền';

  @override
  String get hideAmounts => 'Ẩn số tiền';

  @override
  String get reports => 'Báo cáo';

  @override
  String get trendFlat => 'Tổng tài sản không đổi trong 30 ngày';

  @override
  String trendUp(String amount) {
    return 'Tổng tài sản tăng $amount trong 30 ngày';
  }

  @override
  String trendDown(String amount) {
    return 'Tổng tài sản giảm $amount trong 30 ngày';
  }

  @override
  String get noAllocationData => 'Chưa có dữ liệu phân bổ';

  @override
  String get noAllocationHint =>
      'Thêm tài sản để xem tỷ trọng danh mục của bạn.';

  @override
  String groupCount(int count) {
    return '$count nhóm';
  }

  @override
  String driftWarning(int count) {
    return '$count loại tài sản lệch khỏi tỷ trọng mục tiêu';
  }

  @override
  String get compoundCalculator => 'Máy tính lãi kép';

  @override
  String get initialAmount => 'Số tiền ban đầu';

  @override
  String get monthlyContribution => 'Gửi thêm mỗi tháng';

  @override
  String get annualRate => 'Lãi suất mỗi năm';

  @override
  String get percentPerYear => '%/năm';

  @override
  String get rateRangeError => 'Nhập số từ 0 đến 100';

  @override
  String get duration => 'Thời gian';

  @override
  String yearsCount(int count) {
    return '$count năm';
  }

  @override
  String get byYear => 'Theo từng năm';

  @override
  String get compoundNote =>
      'Lãi được ghép hằng tháng, tiền gửi thêm vào cuối mỗi tháng. Kết quả chỉ để tham khảo, chưa tính thuế, phí và lạm phát.';

  @override
  String afterYears(int count) {
    return 'Sau $count năm bạn có';
  }

  @override
  String get interest => 'Tiền lãi';

  @override
  String yearN(int year) {
    return 'Năm $year';
  }

  @override
  String principalAndInterest(String principal, String interest) {
    return 'Gốc $principal · Lãi $interest';
  }

  @override
  String get netWorthGrowth => 'Tăng trưởng tài sản';

  @override
  String get profitByAsset => 'Lãi/lỗ theo tài sản';

  @override
  String get targetAllocation => 'Tỷ trọng mục tiêu';

  @override
  String get tools => 'Công cụ';

  @override
  String get compoundTeaser =>
      'Gửi đều mỗi tháng thì sau vài năm có bao nhiêu?';

  @override
  String get marketTeaser => 'Giá vàng SJC, DOJI, PNJ và tỷ giá Vietcombank';

  @override
  String get monthlyStats => 'Thống kê theo tháng';

  @override
  String get noTargetYet => 'Chưa đặt tỷ trọng mục tiêu';

  @override
  String get noTargetHint =>
      'Vd. muốn giữ 40% vàng, 60% tiết kiệm. App sẽ báo khi danh mục lệch khỏi tỷ lệ này.';

  @override
  String get setTarget => 'Đặt tỷ trọng';

  @override
  String get addAssetsToCompare => 'Thêm tài sản để so với tỷ trọng mục tiêu.';

  @override
  String driftOverFive(int count) {
    return '$count loại tài sản đang lệch quá 5 điểm % so với mục tiêu. Cân nhắc cân bằng lại.';
  }

  @override
  String get onTarget => 'Danh mục đang sát tỷ trọng mục tiêu.';

  @override
  String currentVsTarget(String current, int target) {
    return 'Hiện $current% · Mục tiêu $target%';
  }

  @override
  String aboveTarget(String points) {
    return 'Nhiều hơn mục tiêu $points điểm %';
  }

  @override
  String belowTarget(String points) {
    return 'Ít hơn mục tiêu $points điểm %';
  }

  @override
  String daysN(int count) {
    return '$count ngày';
  }

  @override
  String inDays(int count) {
    return ' trong $count ngày';
  }

  @override
  String get growthChartEmpty =>
      'Biểu đồ sẽ hiện từ ngày thứ hai. Mỗi ngày bạn thêm hoặc cập nhật tài sản, app ghi lại tổng tài sản của ngày đó.';

  @override
  String get addAssetsForProfit => 'Thêm tài sản để xem lãi/lỗ của từng khoản.';

  @override
  String get totalProfitLoss => 'Tổng lãi/lỗ';

  @override
  String get profitExplain =>
      'Lãi/lỗ là phần giá trị tăng/giảm do cập nhật giá (vàng, cổ phiếu, lãi tiết kiệm…), không tính tiền bạn tự nạp hoặc rút.';

  @override
  String principalShort(String amount) {
    return 'Gốc $amount';
  }

  @override
  String get moneyIn => 'Tiền vào';

  @override
  String get moneyOut => 'Tiền ra';

  @override
  String get monthlyChartEmpty =>
      'Chưa có khoản nạp/rút nào trong 6 tháng qua. Biểu đồ chỉ tính tiền thật vào/ra, không tính cập nhật giá.';

  @override
  String monthYear(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String monthShort(String month) {
    return 'T$month';
  }

  @override
  String plusMillions(int count) {
    return '+$count tr';
  }

  @override
  String get priceChange => 'Chênh lệch giá';

  @override
  String allocationMustBe100(int sum) {
    return 'Tổng tỷ trọng phải đúng 100% (đang là $sum%).';
  }

  @override
  String get allocationCleared => 'Đã bỏ tỷ trọng mục tiêu';

  @override
  String get allocationSaved => 'Đã lưu tỷ trọng mục tiêu';

  @override
  String get reset => 'Đặt lại';

  @override
  String get saveAllocation => 'Lưu tỷ trọng';

  @override
  String get allocationIntro =>
      'Chọn tỷ lệ bạn muốn giữ cho từng loại tài sản. App sẽ cảnh báo khi danh mục lệch quá 5 điểm % so với mục tiêu.';

  @override
  String get total => 'Tổng';

  @override
  String percentMissing(int percent) {
    return 'còn thiếu $percent%';
  }

  @override
  String decreaseType(String type) {
    return 'Giảm $type';
  }

  @override
  String increaseType(String type) {
    return 'Tăng $type';
  }

  @override
  String get linkOpenFailed =>
      'Không mở được trang. Kiểm tra trình duyệt trên máy.';

  @override
  String get loading => 'Đang tải';

  @override
  String get updateReady => 'Đã tải bản mới. Khởi động lại để cập nhật.';

  @override
  String get restartApp => 'Khởi động lại';

  @override
  String get sendFeedback => 'Gửi góp ý';

  @override
  String get sendFeedbackSubtitle => 'Báo lỗi hoặc đề xuất tính năng';

  @override
  String get appVersionTitle => 'Phiên bản';

  @override
  String get copy => 'Sao chép';

  @override
  String noMailApp(String email) {
    return 'Máy chưa có ứng dụng email. Hãy gửi tới $email.';
  }

  @override
  String feedbackMailSubject(String version) {
    return 'Góp ý FinVault $version';
  }

  @override
  String feedbackMailBody(String version, String device) {
    return 'Mình muốn góp ý:\n\n\nNếu là lỗi, các bước để gặp lỗi:\n\n\n---\nPhiên bản: $version\nMáy: $device';
  }

  @override
  String get goldTodayValue => 'Giá trị theo giá hôm nay';

  @override
  String get updateToTodayPrice => 'Cập nhật theo giá hôm nay';

  @override
  String get goldUpToDate => 'Đã đúng theo giá hôm nay.';

  @override
  String get goldUpdated => 'Đã cập nhật giá vàng';

  @override
  String get goldNoQuantity =>
      'Nhập loại và số lượng vàng để cập nhật giá trị bằng một nút.';

  @override
  String get enterGoldQuantity => 'Nhập số lượng vàng';

  @override
  String get goldQuantityOutdated =>
      'Giá trị đã thay đổi từ lần tính trước (nạp, rút hoặc sửa tay). Hãy kiểm tra lại số lượng vàng.';

  @override
  String get reenterGoldQuantity => 'Nhập lại số lượng';

  @override
  String get goldTypeNoPrice => 'Nguồn giá hiện không có loại vàng này.';

  @override
  String get removeGoldQuantity => 'Bỏ số lượng vàng';

  @override
  String get searchTransactionsHint => 'Tìm tài sản hoặc ghi chú...';

  @override
  String get allMonths => 'Mọi tháng';

  @override
  String get filterByMonth => 'Lọc theo tháng';

  @override
  String get netFlow => 'Chênh lệch';

  @override
  String get quickDeposit => 'Nạp tiền';

  @override
  String get quickWithdraw => 'Rút tiền';

  @override
  String get noFlowThisMonth => 'Tháng này chưa nạp hoặc rút';

  @override
  String get newGoalTitle => 'Đặt mục tiêu mới';

  @override
  String get newGoalHint => 'Biết mỗi tháng cần để dành bao nhiêu';

  @override
  String get otherMonthsEmpty => 'Các tháng khác không có giao dịch.';
}
