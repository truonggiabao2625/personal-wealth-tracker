import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @languageSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo điện thoại'**
  String get languageSystem;

  /// No description provided for @languageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get languageTitle;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get yesterday;

  /// No description provided for @pleaseEnter.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập {field}'**
  String pleaseEnter(String field);

  /// No description provided for @pleaseEnterAmount.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập số tiền'**
  String get pleaseEnterAmount;

  /// No description provided for @amountMustBePositive.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền phải lớn hơn 0'**
  String get amountMustBePositive;

  /// No description provided for @errSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.'**
  String get errSessionExpired;

  /// No description provided for @errPermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền với dữ liệu này. Thử đăng nhập lại.'**
  String get errPermissionDenied;

  /// No description provided for @errNoConnection.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Kiểm tra Internet rồi thử lại.'**
  String get errNoConnection;

  /// No description provided for @errNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu không còn tồn tại, có thể đã bị xóa.'**
  String get errNotFound;

  /// No description provided for @errOverloaded.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang quá tải. Vui lòng thử lại sau.'**
  String get errOverloaded;

  /// No description provided for @errSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi khi lưu dữ liệu. Vui lòng thử lại.'**
  String get errSaveFailed;

  /// No description provided for @willSyncLater.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ đồng bộ khi có mạng.'**
  String get willSyncLater;

  /// No description provided for @loadFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được dữ liệu'**
  String get loadFailedTitle;

  /// No description provided for @loadFailedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối Internet rồi bấm Thử lại.'**
  String get loadFailedMessage;

  /// No description provided for @deleteQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xóa?'**
  String get deleteQuestion;

  /// No description provided for @deleteConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xóa \"{item}\"? Không thể hoàn tác.'**
  String deleteConfirm(String item);

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @discardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi?'**
  String get discardTitle;

  /// No description provided for @discardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin bạn vừa nhập chưa được lưu. Bạn có chắc muốn thoát?'**
  String get discardMessage;

  /// No description provided for @stay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In vi, this message translates to:
  /// **'Thoát'**
  String get leave;

  /// No description provided for @pickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get pickDate;

  /// No description provided for @choose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn'**
  String get choose;

  /// No description provided for @dateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get dateLabel;

  /// No description provided for @dateInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Ngày không hợp lệ'**
  String get dateInvalid;

  /// No description provided for @dateOutOfRange.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nằm ngoài phạm vi'**
  String get dateOutOfRange;

  /// No description provided for @notSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn'**
  String get notSelected;

  /// No description provided for @clearDate.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chọn ngày'**
  String get clearDate;

  /// No description provided for @navDashboard.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navDashboard;

  /// No description provided for @navAssets.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản'**
  String get navAssets;

  /// No description provided for @navGoals.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get navGoals;

  /// No description provided for @navSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get navSettings;

  /// No description provided for @assetType_cash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get assetType_cash;

  /// No description provided for @assetType_savings.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm'**
  String get assetType_savings;

  /// No description provided for @assetType_gold.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get assetType_gold;

  /// No description provided for @assetType_stock.
  ///
  /// In vi, this message translates to:
  /// **'Chứng khoán'**
  String get assetType_stock;

  /// No description provided for @assetType_crypto.
  ///
  /// In vi, this message translates to:
  /// **'Tiền số'**
  String get assetType_crypto;

  /// No description provided for @assetType_realEstate.
  ///
  /// In vi, this message translates to:
  /// **'Bất động sản'**
  String get assetType_realEstate;

  /// No description provided for @assetType_other.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get assetType_other;

  /// No description provided for @txDeposit.
  ///
  /// In vi, this message translates to:
  /// **'Nạp thêm'**
  String get txDeposit;

  /// No description provided for @txWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút ra'**
  String get txWithdraw;

  /// No description provided for @txAdjust.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh giá'**
  String get txAdjust;

  /// No description provided for @themeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo điện thoại'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// No description provided for @reminderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day} hằng tháng, {time}'**
  String reminderLabel(int day, String time);

  /// No description provided for @errPriceUnreadable.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu giá nhận về không đọc được.'**
  String get errPriceUnreadable;

  /// No description provided for @errPriceBusy.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn giá đang bận. Vui lòng thử lại sau ít phút.'**
  String get errPriceBusy;

  /// No description provided for @notifChannelName.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc tích lũy'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc cập nhật tài sản và tích lũy hằng tháng'**
  String get notifChannelDesc;

  /// No description provided for @notifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày tích lũy rồi'**
  String get notifTitle;

  /// No description provided for @notifBody.
  ///
  /// In vi, this message translates to:
  /// **'Mở FinVault để ghi khoản tích lũy tháng này và cập nhật giá trị tài sản.'**
  String get notifBody;

  /// No description provided for @pleaseEnterName.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ tên'**
  String get pleaseEnterName;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email'**
  String get pleaseEnterEmail;

  /// No description provided for @emailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ'**
  String get emailInvalid;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 6 ký tự'**
  String get passwordTooShort;

  /// No description provided for @pleaseRepeatPassword.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lại mật khẩu'**
  String get pleaseRepeatPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu nhập lại không khớp'**
  String get passwordMismatch;

  /// No description provided for @adjustNote.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật giá trị'**
  String get adjustNote;

  /// No description provided for @errProfileNotSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tài khoản nhưng chưa lưu được hồ sơ. Vui lòng thử lại sau.'**
  String get errProfileNotSaved;

  /// No description provided for @errCurrentPasswordWrong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại không đúng.'**
  String get errCurrentPasswordWrong;

  /// No description provided for @errPasswordWrong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu không đúng.'**
  String get errPasswordWrong;

  /// No description provided for @errGoogleAccountMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản Google vừa chọn không phải tài khoản đang đăng nhập.'**
  String get errGoogleAccountMismatch;

  /// No description provided for @errGoogleNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập Google chưa được cấu hình cho ứng dụng này.'**
  String get errGoogleNotConfigured;

  /// No description provided for @errGoogleInterrupted.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập Google bị gián đoạn. Vui lòng thử lại.'**
  String get errGoogleInterrupted;

  /// No description provided for @errGooglePickerUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được hộp chọn tài khoản Google trên máy này.'**
  String get errGooglePickerUnavailable;

  /// No description provided for @errGoogleFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đăng nhập được bằng Google. Vui lòng thử lại.'**
  String get errGoogleFailed;

  /// No description provided for @errEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ.'**
  String get errEmailInvalid;

  /// No description provided for @errWrongCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu không đúng.'**
  String get errWrongCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã được đăng ký.'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu quá yếu, cần ít nhất 6 ký tự.'**
  String get errWeakPassword;

  /// No description provided for @errTooManyRequests.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thử quá nhiều lần. Vui lòng đợi một lúc rồi thử lại.'**
  String get errTooManyRequests;

  /// No description provided for @errRequiresRecentLogin.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đăng xuất, đăng nhập lại rồi thử lần nữa.'**
  String get errRequiresRecentLogin;

  /// No description provided for @errNoNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng. Kiểm tra Internet rồi thử lại.'**
  String get errNoNetwork;

  /// No description provided for @errUserDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này đã bị khóa.'**
  String get errUserDisabled;

  /// No description provided for @errProviderDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Cách đăng nhập này chưa được bật. Vui lòng liên hệ hỗ trợ.'**
  String get errProviderDisabled;

  /// No description provided for @errGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra. Vui lòng thử lại.'**
  String get errGeneric;

  /// No description provided for @errUseEmailPassword.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã đăng ký bằng mật khẩu. Hãy đăng nhập bằng email và mật khẩu.'**
  String get errUseEmailPassword;

  /// No description provided for @resetSent.
  ///
  /// In vi, this message translates to:
  /// **'Nếu email đã đăng ký, bạn sẽ nhận được thư đặt lại mật khẩu. Kiểm tra cả mục Spam.'**
  String get resetSent;

  /// No description provided for @forgotSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email bạn đã đăng ký. Chúng tôi sẽ gửi đường dẫn để bạn đặt mật khẩu mới.'**
  String get forgotSubtitle;

  /// No description provided for @forgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPassword;

  /// No description provided for @sendResetEmail.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thư đặt lại'**
  String get sendResetEmail;

  /// No description provided for @email.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @welcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để tiếp tục quản lý tài sản của bạn.'**
  String get loginSubtitle;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get signIn;

  /// No description provided for @noAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản?'**
  String get noAccount;

  /// No description provided for @registerNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký ngay'**
  String get registerNow;

  /// No description provided for @createAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get createAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu theo dõi tài sản tích lũy của bạn chỉ trong một phút.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên'**
  String get fullName;

  /// No description provided for @atLeast6Chars.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 6 ký tự'**
  String get atLeast6Chars;

  /// No description provided for @repeatPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu'**
  String get repeatPassword;

  /// No description provided for @or.
  ///
  /// In vi, this message translates to:
  /// **'hoặc'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get continueWithGoogle;

  /// No description provided for @showPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get hidePassword;

  /// No description provided for @signOutQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất?'**
  String get signOutQuestion;

  /// No description provided for @signOutMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ cần đăng nhập lại để dùng ứng dụng.'**
  String get signOutMessage;

  /// No description provided for @signOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get signOut;

  /// No description provided for @appearance.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get appearance;

  /// No description provided for @sectionReminders.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get sectionReminders;

  /// No description provided for @sectionData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get sectionData;

  /// No description provided for @sectionInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin'**
  String get sectionInfo;

  /// No description provided for @privacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get privacyPolicy;

  /// No description provided for @contactSupport.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ hỗ trợ'**
  String get contactSupport;

  /// No description provided for @sectionAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get sectionAccount;

  /// No description provided for @changeDisplayName.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên hiển thị'**
  String get changeDisplayName;

  /// No description provided for @noName.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt tên'**
  String get noName;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @deleteAccount.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn tài khoản và toàn bộ dữ liệu'**
  String get deleteAccountSubtitle;

  /// No description provided for @emailVerified.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác thực email'**
  String get emailVerified;

  /// No description provided for @themeTileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện sáng/tối'**
  String get themeTileTitle;

  /// No description provided for @nameChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi tên hiển thị'**
  String get nameChanged;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @passwordChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu'**
  String get passwordChanged;

  /// No description provided for @currentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get currentPassword;

  /// No description provided for @pleaseEnterCurrentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu hiện tại'**
  String get pleaseEnterCurrentPassword;

  /// No description provided for @newPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPassword;

  /// No description provided for @newPasswordSame.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải khác mật khẩu hiện tại'**
  String get newPasswordSame;

  /// No description provided for @repeatNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get repeatNewPassword;

  /// No description provided for @accountDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa tài khoản và toàn bộ dữ liệu.'**
  String get accountDeleted;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ tài sản, giao dịch, mục tiêu và lịch sử tài sản của bạn sẽ bị xóa vĩnh viễn, không thể khôi phục.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountGoogleHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm \"Xóa vĩnh viễn\" rồi chọn lại tài khoản Google của bạn để xác nhận.'**
  String get deleteAccountGoogleHint;

  /// No description provided for @enterPasswordToConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu để xác nhận'**
  String get enterPasswordToConfirm;

  /// No description provided for @deleteForever.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn'**
  String get deleteForever;

  /// No description provided for @exportNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu nào để xuất.'**
  String get exportNoData;

  /// No description provided for @exportSubject.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu FinVault {date}'**
  String exportSubject(String date);

  /// No description provided for @exportFileAssets.
  ///
  /// In vi, this message translates to:
  /// **'finvault_tai_san'**
  String get exportFileAssets;

  /// No description provided for @exportFileTransactions.
  ///
  /// In vi, this message translates to:
  /// **'finvault_giao_dich'**
  String get exportFileTransactions;

  /// No description provided for @exportFileGoals.
  ///
  /// In vi, this message translates to:
  /// **'finvault_muc_tieu'**
  String get exportFileGoals;

  /// No description provided for @exportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xuất được dữ liệu. Vui lòng thử lại.'**
  String get exportFailed;

  /// No description provided for @exportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu ra CSV'**
  String get exportTitle;

  /// No description provided for @exportSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản, giao dịch, mục tiêu'**
  String get exportSubtitle;

  /// No description provided for @reminderOff.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt nhắc tích lũy'**
  String get reminderOff;

  /// No description provided for @reminderWillRemind.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ nhắc {when}'**
  String reminderWillRemind(String when);

  /// No description provided for @notifPermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'FinVault chưa được phép gửi thông báo. Hãy bật trong Cài đặt điện thoại → Ứng dụng → FinVault → Thông báo.'**
  String get notifPermissionDenied;

  /// No description provided for @reminderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc tích lũy hằng tháng'**
  String get reminderTitle;

  /// No description provided for @reminderIsOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt'**
  String get reminderIsOff;

  /// No description provided for @reminderTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhắc'**
  String get reminderTime;

  /// No description provided for @reminderSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch nhắc tích lũy'**
  String get reminderSchedule;

  /// No description provided for @dayOfMonth.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trong tháng'**
  String get dayOfMonth;

  /// No description provided for @dayN.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String dayN(int day);

  /// No description provided for @dayRangeHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có ngày 1–28 để tháng nào cũng nhắc được.'**
  String get dayRangeHint;

  /// No description provided for @csvName.
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get csvName;

  /// No description provided for @csvType.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get csvType;

  /// No description provided for @csvValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị (đồng)'**
  String get csvValue;

  /// No description provided for @csvUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật'**
  String get csvUpdated;

  /// No description provided for @csvNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get csvNote;

  /// No description provided for @csvDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get csvDate;

  /// No description provided for @csvAsset.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản'**
  String get csvAsset;

  /// No description provided for @csvAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền (đồng)'**
  String get csvAmount;

  /// No description provided for @csvSigned.
  ///
  /// In vi, this message translates to:
  /// **'Có dấu (đồng)'**
  String get csvSigned;

  /// No description provided for @csvTarget.
  ///
  /// In vi, this message translates to:
  /// **'Cần (đồng)'**
  String get csvTarget;

  /// No description provided for @csvSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã có (đồng)'**
  String get csvSaved;

  /// No description provided for @csvProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ (%)'**
  String get csvProgress;

  /// No description provided for @csvDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn'**
  String get csvDeadline;

  /// No description provided for @valueHistory.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị qua các lần thay đổi'**
  String get valueHistory;

  /// No description provided for @transactionsCount.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch ({count})'**
  String transactionsCount(int count);

  /// No description provided for @noTransactionsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào'**
  String get noTransactionsYet;

  /// No description provided for @assetNoTxHint.
  ///
  /// In vi, this message translates to:
  /// **'Nạp thêm, rút ra hoặc sửa giá trị tài sản sẽ được ghi lại ở đây.'**
  String get assetNoTxHint;

  /// No description provided for @editAsset.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tài sản'**
  String get editAsset;

  /// No description provided for @updatedWhen.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật {when}'**
  String updatedWhen(String when);

  /// No description provided for @currentValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị hiện tại'**
  String get currentValue;

  /// No description provided for @principal.
  ///
  /// In vi, this message translates to:
  /// **'Tiền gốc'**
  String get principal;

  /// No description provided for @profitLoss.
  ///
  /// In vi, this message translates to:
  /// **'Lãi/lỗ'**
  String get profitLoss;

  /// No description provided for @assetChartEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ sẽ hiện khi tài sản có giao dịch hoặc được cập nhật giá trị.'**
  String get assetChartEmpty;

  /// No description provided for @now.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại'**
  String get now;

  /// No description provided for @assetUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật tài sản'**
  String get assetUpdated;

  /// No description provided for @assetAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm tài sản'**
  String get assetAdded;

  /// No description provided for @addAsset.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản'**
  String get addAsset;

  /// No description provided for @saveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get saveChanges;

  /// No description provided for @assetNameLower.
  ///
  /// In vi, this message translates to:
  /// **'tên tài sản'**
  String get assetNameLower;

  /// No description provided for @assetDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa tài sản và các giao dịch của nó'**
  String get assetDeleted;

  /// No description provided for @deleteAsset.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài sản'**
  String get deleteAsset;

  /// No description provided for @assetType.
  ///
  /// In vi, this message translates to:
  /// **'Loại tài sản'**
  String get assetType;

  /// No description provided for @assetName.
  ///
  /// In vi, this message translates to:
  /// **'Tên tài sản'**
  String get assetName;

  /// No description provided for @assetNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Vd. Tiết kiệm Vietcombank'**
  String get assetNameHint;

  /// No description provided for @useGoldPrice.
  ///
  /// In vi, this message translates to:
  /// **'Tính theo giá vàng hôm nay'**
  String get useGoldPrice;

  /// No description provided for @noteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (không bắt buộc)'**
  String get noteOptional;

  /// No description provided for @assetNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Vd. lãi suất, kỳ hạn, số lượng'**
  String get assetNoteHint;

  /// No description provided for @sortValueDesc.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị cao nhất'**
  String get sortValueDesc;

  /// No description provided for @sortRecent.
  ///
  /// In vi, this message translates to:
  /// **'Mới cập nhật'**
  String get sortRecent;

  /// No description provided for @sortNameAsc.
  ///
  /// In vi, this message translates to:
  /// **'Tên A–Z'**
  String get sortNameAsc;

  /// No description provided for @searchAssetsHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tài sản hoặc ghi chú...'**
  String get searchAssetsHint;

  /// No description provided for @goldAndRates.
  ///
  /// In vi, this message translates to:
  /// **'Giá vàng & tỷ giá'**
  String get goldAndRates;

  /// No description provided for @closeSearch.
  ///
  /// In vi, this message translates to:
  /// **'Đóng tìm kiếm'**
  String get closeSearch;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get search;

  /// No description provided for @sort.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get sort;

  /// No description provided for @totalValue.
  ///
  /// In vi, this message translates to:
  /// **'Tổng giá trị'**
  String get totalValue;

  /// No description provided for @totalOfType.
  ///
  /// In vi, this message translates to:
  /// **'Tổng {type}'**
  String totalOfType(String type);

  /// No description provided for @percentOfPortfolio.
  ///
  /// In vi, this message translates to:
  /// **'{percent}% danh mục'**
  String percentOfPortfolio(String percent);

  /// No description provided for @assetsCountSorted.
  ///
  /// In vi, this message translates to:
  /// **'{count} tài sản · Sắp xếp: {sort}'**
  String assetsCountSorted(int count, String sort);

  /// No description provided for @allCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String allCount(int count);

  /// No description provided for @noAssetsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài sản nào'**
  String get noAssetsYet;

  /// No description provided for @noMatchingAssets.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tài sản phù hợp'**
  String get noMatchingAssets;

  /// No description provided for @noAssetsHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm \"Thêm tài sản\" để bắt đầu theo dõi.'**
  String get noAssetsHint;

  /// No description provided for @noMatchHint.
  ///
  /// In vi, this message translates to:
  /// **'Thử đổi từ khóa hoặc xóa bộ lọc hiện tại.'**
  String get noMatchHint;

  /// No description provided for @viewAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get viewAll;

  /// No description provided for @profitLine.
  ///
  /// In vi, this message translates to:
  /// **'Lãi {amount}'**
  String profitLine(String amount);

  /// No description provided for @lossLine.
  ///
  /// In vi, this message translates to:
  /// **'Lỗ {amount}'**
  String lossLine(String amount);

  /// No description provided for @goldPerTael.
  ///
  /// In vi, this message translates to:
  /// **'Giá vàng (mỗi lượng)'**
  String get goldPerTael;

  /// No description provided for @vcbRates.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ giá Vietcombank'**
  String get vcbRates;

  /// No description provided for @marketSourceNote.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: vang.today (giá vàng), Vietcombank (tỷ giá). Giá chỉ để tham khảo, có thể khác giá giao dịch thực tế. Kéo xuống để cập nhật.'**
  String get marketSourceNote;

  /// No description provided for @priceLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lấy được giá. Vui lòng thử lại.'**
  String get priceLoadFailed;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @buyPrice.
  ///
  /// In vi, this message translates to:
  /// **'Mua vào'**
  String get buyPrice;

  /// No description provided for @sellPrice.
  ///
  /// In vi, this message translates to:
  /// **'Bán ra'**
  String get sellPrice;

  /// No description provided for @worldGold.
  ///
  /// In vi, this message translates to:
  /// **'Vàng thế giới'**
  String get worldGold;

  /// No description provided for @transferBuy.
  ///
  /// In vi, this message translates to:
  /// **'Mua CK'**
  String get transferBuy;

  /// No description provided for @currencyConverter.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngoại tệ'**
  String get currencyConverter;

  /// No description provided for @amount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get amount;

  /// No description provided for @currency.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get currency;

  /// No description provided for @approximately.
  ///
  /// In vi, this message translates to:
  /// **'Bằng khoảng'**
  String get approximately;

  /// No description provided for @goldPriceLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lấy được giá vàng.'**
  String get goldPriceLoadFailed;

  /// No description provided for @noPriceData.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn giá hiện không có dữ liệu.'**
  String get noPriceData;

  /// No description provided for @goldType.
  ///
  /// In vi, this message translates to:
  /// **'Loại vàng'**
  String get goldType;

  /// No description provided for @quantity.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get quantity;

  /// No description provided for @chiUnit.
  ///
  /// In vi, this message translates to:
  /// **'chỉ'**
  String get chiUnit;

  /// No description provided for @taelToChi.
  ///
  /// In vi, this message translates to:
  /// **'1 lượng = 10 chỉ'**
  String get taelToChi;

  /// No description provided for @buyPricePerTael.
  ///
  /// In vi, this message translates to:
  /// **'Giá mua vào {price}/lượng'**
  String buyPricePerTael(String price);

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @useThisAmount.
  ///
  /// In vi, this message translates to:
  /// **'Dùng số này'**
  String get useThisAmount;

  /// No description provided for @goldSjcBar.
  ///
  /// In vi, this message translates to:
  /// **'Vàng miếng SJC'**
  String get goldSjcBar;

  /// No description provided for @goldSjcRing.
  ///
  /// In vi, this message translates to:
  /// **'Nhẫn SJC 9999'**
  String get goldSjcRing;

  /// No description provided for @goldDojiHcm.
  ///
  /// In vi, this message translates to:
  /// **'DOJI TP.HCM'**
  String get goldDojiHcm;

  /// No description provided for @goldDojiHn.
  ///
  /// In vi, this message translates to:
  /// **'DOJI Hà Nội'**
  String get goldDojiHn;

  /// No description provided for @curUSD.
  ///
  /// In vi, this message translates to:
  /// **'Đô la Mỹ'**
  String get curUSD;

  /// No description provided for @curEUR.
  ///
  /// In vi, this message translates to:
  /// **'Euro'**
  String get curEUR;

  /// No description provided for @curJPY.
  ///
  /// In vi, this message translates to:
  /// **'Yên Nhật'**
  String get curJPY;

  /// No description provided for @curCNY.
  ///
  /// In vi, this message translates to:
  /// **'Nhân dân tệ'**
  String get curCNY;

  /// No description provided for @curKRW.
  ///
  /// In vi, this message translates to:
  /// **'Won Hàn Quốc'**
  String get curKRW;

  /// No description provided for @curGBP.
  ///
  /// In vi, this message translates to:
  /// **'Bảng Anh'**
  String get curGBP;

  /// No description provided for @curAUD.
  ///
  /// In vi, this message translates to:
  /// **'Đô la Úc'**
  String get curAUD;

  /// No description provided for @curSGD.
  ///
  /// In vi, this message translates to:
  /// **'Đô la Singapore'**
  String get curSGD;

  /// No description provided for @curTHB.
  ///
  /// In vi, this message translates to:
  /// **'Baht Thái'**
  String get curTHB;

  /// No description provided for @maxWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ rút được tối đa {amount}'**
  String maxWithdraw(String amount);

  /// No description provided for @nothingToWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản không còn tiền để rút'**
  String get nothingToWithdraw;

  /// No description provided for @minDeposit.
  ///
  /// In vi, this message translates to:
  /// **'Cần nạp ít nhất {amount} vì tài sản đã rút bớt sau đó'**
  String minDeposit(String amount);

  /// No description provided for @transactionUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật giao dịch'**
  String get transactionUpdated;

  /// No description provided for @transactionAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm giao dịch'**
  String get transactionAdded;

  /// No description provided for @editTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Sửa giao dịch'**
  String get editTransaction;

  /// No description provided for @addTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch'**
  String get addTransaction;

  /// No description provided for @cantDeleteWithdrawn.
  ///
  /// In vi, this message translates to:
  /// **'Không xóa được: số tiền này đã được rút ra sau đó. Hãy xóa hoặc sửa giao dịch rút trước.'**
  String get cantDeleteWithdrawn;

  /// No description provided for @transactionDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa giao dịch'**
  String get transactionDeleted;

  /// No description provided for @deleteTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Xóa giao dịch'**
  String get deleteTransaction;

  /// No description provided for @saveTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu giao dịch'**
  String get saveTransaction;

  /// No description provided for @noAssetsAddFirst.
  ///
  /// In vi, this message translates to:
  /// **'Hãy thêm một tài sản trước, rồi nạp hoặc rút tiền.'**
  String get noAssetsAddFirst;

  /// No description provided for @chooseAsset.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tài sản'**
  String get chooseAsset;

  /// No description provided for @pleaseChooseAsset.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn tài sản'**
  String get pleaseChooseAsset;

  /// No description provided for @transactionDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày giao dịch'**
  String get transactionDate;

  /// No description provided for @transactionHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử giao dịch'**
  String get transactionHistory;

  /// No description provided for @moneyInThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào tháng này'**
  String get moneyInThisMonth;

  /// No description provided for @moneyOutThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ra tháng này'**
  String get moneyOutThisMonth;

  /// No description provided for @netThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch tháng này'**
  String get netThisMonth;

  /// No description provided for @noMatchingTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch phù hợp'**
  String get noMatchingTransactions;

  /// No description provided for @noTxHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm \"Thêm giao dịch\" để ghi lại dòng tiền.'**
  String get noTxHint;

  /// No description provided for @assetsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được tài sản. Vui lòng thử lại.'**
  String get assetsLoadFailed;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get edit;

  /// No description provided for @editOrDeleteTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hoặc xóa giao dịch'**
  String get editOrDeleteTransaction;

  /// No description provided for @autoTxExplain.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch này được tạo tự động khi bạn sửa giá trị tài sản. Muốn thay đổi, hãy sửa giá trị trong mục Tài sản.'**
  String get autoTxExplain;

  /// No description provided for @valueChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao giá trị thay đổi?'**
  String get valueChangeTitle;

  /// No description provided for @valueChangeRange.
  ///
  /// In vi, this message translates to:
  /// **'Từ {from} thành {to}'**
  String valueChangeRange(String from, String to);

  /// No description provided for @reasonPriceUp.
  ///
  /// In vi, this message translates to:
  /// **'Giá lên'**
  String get reasonPriceUp;

  /// No description provided for @reasonPriceDown.
  ///
  /// In vi, this message translates to:
  /// **'Giá xuống'**
  String get reasonPriceDown;

  /// No description provided for @reasonPriceHint.
  ///
  /// In vi, this message translates to:
  /// **'Tính vào lãi/lỗ. Vd. giá vàng, cổ phiếu, lãi tiết kiệm'**
  String get reasonPriceHint;

  /// No description provided for @reasonMoneyIn.
  ///
  /// In vi, this message translates to:
  /// **'Vừa nạp thêm'**
  String get reasonMoneyIn;

  /// No description provided for @reasonMoneyOut.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút hoặc tiêu bớt'**
  String get reasonMoneyOut;

  /// No description provided for @reasonMoneyHint.
  ///
  /// In vi, this message translates to:
  /// **'Tính là tiền vào/ra, không phải lãi/lỗ'**
  String get reasonMoneyHint;

  /// No description provided for @reasonMistake.
  ///
  /// In vi, this message translates to:
  /// **'Nhập sai, sửa lại'**
  String get reasonMistake;

  /// No description provided for @reasonMistakeHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ sửa số, không tính lãi/lỗ'**
  String get reasonMistakeHint;

  /// No description provided for @notProfitAction.
  ///
  /// In vi, this message translates to:
  /// **'Không tính là lãi/lỗ'**
  String get notProfitAction;

  /// No description provided for @notProfitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tính là lãi/lỗ?'**
  String get notProfitTitle;

  /// No description provided for @notProfitMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn khi {amount} này chỉ là do sửa số nhập sai. Giá trị tài sản giữ nguyên, dòng này sẽ bị xóa khỏi lịch sử.'**
  String notProfitMessage(String amount);

  /// No description provided for @notProfitConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi lãi/lỗ'**
  String get notProfitConfirm;

  /// No description provided for @notProfitDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ khỏi lãi/lỗ'**
  String get notProfitDone;

  /// No description provided for @goalUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật mục tiêu'**
  String get goalUpdated;

  /// No description provided for @goalAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm mục tiêu'**
  String get goalAdded;

  /// No description provided for @editGoal.
  ///
  /// In vi, this message translates to:
  /// **'Sửa mục tiêu'**
  String get editGoal;

  /// No description provided for @addGoal.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục tiêu'**
  String get addGoal;

  /// No description provided for @goalNameLower.
  ///
  /// In vi, this message translates to:
  /// **'tên mục tiêu'**
  String get goalNameLower;

  /// No description provided for @goalDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa mục tiêu'**
  String get goalDeleted;

  /// No description provided for @previewEnterTarget.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền mục tiêu để xem gợi ý.'**
  String get previewEnterTarget;

  /// No description provided for @previewDone.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tích lũy đủ cho mục tiêu này!'**
  String get previewDone;

  /// No description provided for @previewOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn chót đã qua, còn thiếu {amount}. Chọn hạn chót mới để biết mỗi tháng cần để dành bao nhiêu.'**
  String previewOverdue(String amount);

  /// No description provided for @previewNoDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu {amount}. Chọn hạn chót để biết mỗi tháng cần để dành bao nhiêu.'**
  String previewNoDeadline(String amount);

  /// No description provided for @previewMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi tháng cần để dành {amount} trong {months} tháng.'**
  String previewMonthly(String amount, int months);

  /// No description provided for @deleteGoal.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mục tiêu'**
  String get deleteGoal;

  /// No description provided for @goalName.
  ///
  /// In vi, this message translates to:
  /// **'Tên mục tiêu'**
  String get goalName;

  /// No description provided for @goalNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Vd. Mua xe máy'**
  String get goalNameHint;

  /// No description provided for @goalTarget.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền mục tiêu'**
  String get goalTarget;

  /// No description provided for @savedSoFar.
  ///
  /// In vi, this message translates to:
  /// **'Đã tích lũy được'**
  String get savedSoFar;

  /// No description provided for @linkedSavedHelper.
  ///
  /// In vi, this message translates to:
  /// **'Tự cập nhật theo giá trị tài sản mỗi khi bạn nạp, rút hoặc sửa giá.'**
  String get linkedSavedHelper;

  /// No description provided for @deadlineOptional.
  ///
  /// In vi, this message translates to:
  /// **'Hạn chót (không bắt buộc)'**
  String get deadlineOptional;

  /// No description provided for @noDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Không đặt hạn'**
  String get noDeadline;

  /// No description provided for @projectedProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ dự kiến'**
  String get projectedProgress;

  /// No description provided for @linkAssetOptional.
  ///
  /// In vi, this message translates to:
  /// **'Góp từ tài sản (không bắt buộc)'**
  String get linkAssetOptional;

  /// No description provided for @noLinkManual.
  ///
  /// In vi, this message translates to:
  /// **'Không liên kết, tự nhập số tiền'**
  String get noLinkManual;

  /// No description provided for @noGoalsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mục tiêu nào'**
  String get noGoalsYet;

  /// No description provided for @noGoalsHint.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mục tiêu để biết mỗi tháng cần để dành bao nhiêu.'**
  String get noGoalsHint;

  /// No description provided for @inProgressCount.
  ///
  /// In vi, this message translates to:
  /// **'Đang thực hiện ({count})'**
  String inProgressCount(int count);

  /// No description provided for @completedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành ({count})'**
  String completedCount(int count);

  /// No description provided for @saved.
  ///
  /// In vi, this message translates to:
  /// **'Đã tích lũy'**
  String get saved;

  /// No description provided for @ofTarget.
  ///
  /// In vi, this message translates to:
  /// **'trên {amount}'**
  String ofTarget(String amount);

  /// No description provided for @goalsCompletedRatio.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} mục tiêu hoàn thành'**
  String goalsCompletedRatio(int done, int total);

  /// No description provided for @deadlineOn.
  ///
  /// In vi, this message translates to:
  /// **'Hạn chót {date}'**
  String deadlineOn(String date);

  /// No description provided for @linkedToAsset.
  ///
  /// In vi, this message translates to:
  /// **'Theo tài sản {name}'**
  String linkedToAsset(String name);

  /// No description provided for @completed.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get completed;

  /// No description provided for @remainingAmount.
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount}'**
  String remainingAmount(String amount);

  /// No description provided for @overdueHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã quá hạn, còn thiếu {amount}. Hãy dời hạn chót cho phù hợp.'**
  String overdueHint(String amount);

  /// No description provided for @missingAmount.
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu {amount}'**
  String missingAmount(String amount);

  /// No description provided for @saveMonthlyToMeet.
  ///
  /// In vi, this message translates to:
  /// **'Cần để dành {amount}/tháng trong {months} tháng để kịp hạn'**
  String saveMonthlyToMeet(String amount, int months);

  /// No description provided for @savingsReminders.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở tích lũy'**
  String get savingsReminders;

  /// No description provided for @remindersSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi tiến độ mục tiêu và dòng tiền tháng này.'**
  String get remindersSubtitle;

  /// No description provided for @noNewReminders.
  ///
  /// In vi, this message translates to:
  /// **'Không có nhắc nhở mới'**
  String get noNewReminders;

  /// No description provided for @noActiveGoals.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mục tiêu nào đang thực hiện.'**
  String get noActiveGoals;

  /// No description provided for @setMonthlyReminder.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lịch nhắc hằng tháng'**
  String get setMonthlyReminder;

  /// No description provided for @allocation.
  ///
  /// In vi, this message translates to:
  /// **'Phân bổ tài sản'**
  String get allocation;

  /// No description provided for @goalsInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu đang thực hiện'**
  String get goalsInProgress;

  /// No description provided for @recentTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch gần đây'**
  String get recentTransactions;

  /// No description provided for @firstTxHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lại lần nạp hoặc rút tiền đầu tiên.'**
  String get firstTxHint;

  /// No description provided for @overdueShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã quá hạn · còn thiếu {amount}'**
  String overdueShort(String amount);

  /// No description provided for @shouldSaveMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Nên để dành {amount}/tháng'**
  String shouldSaveMonthly(String amount);

  /// No description provided for @goodMorning.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng,'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi chiều,'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi tối,'**
  String get goodEvening;

  /// No description provided for @there.
  ///
  /// In vi, this message translates to:
  /// **'bạn'**
  String get there;

  /// No description provided for @remindersTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở & thông báo'**
  String get remindersTooltip;

  /// No description provided for @flowThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'{amount} tháng này'**
  String flowThisMonth(String amount);

  /// No description provided for @netWorth.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tài sản'**
  String get netWorth;

  /// No description provided for @showAmounts.
  ///
  /// In vi, this message translates to:
  /// **'Hiện số tiền'**
  String get showAmounts;

  /// No description provided for @hideAmounts.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn số tiền'**
  String get hideAmounts;

  /// No description provided for @reports.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get reports;

  /// No description provided for @trendFlat.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tài sản không đổi trong 30 ngày'**
  String get trendFlat;

  /// No description provided for @trendUp.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tài sản tăng {amount} trong 30 ngày'**
  String trendUp(String amount);

  /// No description provided for @trendDown.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tài sản giảm {amount} trong 30 ngày'**
  String trendDown(String amount);

  /// No description provided for @noAllocationData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu phân bổ'**
  String get noAllocationData;

  /// No description provided for @noAllocationHint.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản để xem tỷ trọng danh mục của bạn.'**
  String get noAllocationHint;

  /// No description provided for @groupCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} nhóm'**
  String groupCount(int count);

  /// No description provided for @driftWarning.
  ///
  /// In vi, this message translates to:
  /// **'{count} loại tài sản lệch khỏi tỷ trọng mục tiêu'**
  String driftWarning(int count);

  /// No description provided for @compoundCalculator.
  ///
  /// In vi, this message translates to:
  /// **'Máy tính lãi kép'**
  String get compoundCalculator;

  /// No description provided for @initialAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền ban đầu'**
  String get initialAmount;

  /// No description provided for @monthlyContribution.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thêm mỗi tháng'**
  String get monthlyContribution;

  /// No description provided for @annualRate.
  ///
  /// In vi, this message translates to:
  /// **'Lãi suất mỗi năm'**
  String get annualRate;

  /// No description provided for @percentPerYear.
  ///
  /// In vi, this message translates to:
  /// **'%/năm'**
  String get percentPerYear;

  /// No description provided for @rateRangeError.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số từ 0 đến 100'**
  String get rateRangeError;

  /// No description provided for @duration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get duration;

  /// No description provided for @yearsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} năm'**
  String yearsCount(int count);

  /// No description provided for @byYear.
  ///
  /// In vi, this message translates to:
  /// **'Theo từng năm'**
  String get byYear;

  /// No description provided for @compoundNote.
  ///
  /// In vi, this message translates to:
  /// **'Lãi được ghép hằng tháng, tiền gửi thêm vào cuối mỗi tháng. Kết quả chỉ để tham khảo, chưa tính thuế, phí và lạm phát.'**
  String get compoundNote;

  /// No description provided for @afterYears.
  ///
  /// In vi, this message translates to:
  /// **'Sau {count} năm bạn có'**
  String afterYears(int count);

  /// No description provided for @interest.
  ///
  /// In vi, this message translates to:
  /// **'Tiền lãi'**
  String get interest;

  /// No description provided for @yearN.
  ///
  /// In vi, this message translates to:
  /// **'Năm {year}'**
  String yearN(int year);

  /// No description provided for @principalAndInterest.
  ///
  /// In vi, this message translates to:
  /// **'Gốc {principal} · Lãi {interest}'**
  String principalAndInterest(String principal, String interest);

  /// No description provided for @netWorthGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Tăng trưởng tài sản'**
  String get netWorthGrowth;

  /// No description provided for @profitByAsset.
  ///
  /// In vi, this message translates to:
  /// **'Lãi/lỗ theo tài sản'**
  String get profitByAsset;

  /// No description provided for @targetAllocation.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ trọng mục tiêu'**
  String get targetAllocation;

  /// No description provided for @tools.
  ///
  /// In vi, this message translates to:
  /// **'Công cụ'**
  String get tools;

  /// No description provided for @compoundTeaser.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đều mỗi tháng thì sau vài năm có bao nhiêu?'**
  String get compoundTeaser;

  /// No description provided for @marketTeaser.
  ///
  /// In vi, this message translates to:
  /// **'Giá vàng SJC, DOJI, PNJ và tỷ giá Vietcombank'**
  String get marketTeaser;

  /// No description provided for @monthlyStats.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê theo tháng'**
  String get monthlyStats;

  /// No description provided for @noTargetYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt tỷ trọng mục tiêu'**
  String get noTargetYet;

  /// No description provided for @noTargetHint.
  ///
  /// In vi, this message translates to:
  /// **'Vd. muốn giữ 40% vàng, 60% tiết kiệm. App sẽ báo khi danh mục lệch khỏi tỷ lệ này.'**
  String get noTargetHint;

  /// No description provided for @setTarget.
  ///
  /// In vi, this message translates to:
  /// **'Đặt tỷ trọng'**
  String get setTarget;

  /// No description provided for @addAssetsToCompare.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản để so với tỷ trọng mục tiêu.'**
  String get addAssetsToCompare;

  /// No description provided for @driftOverFive.
  ///
  /// In vi, this message translates to:
  /// **'{count} loại tài sản đang lệch quá 5 điểm % so với mục tiêu. Cân nhắc cân bằng lại.'**
  String driftOverFive(int count);

  /// No description provided for @onTarget.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục đang sát tỷ trọng mục tiêu.'**
  String get onTarget;

  /// No description provided for @currentVsTarget.
  ///
  /// In vi, this message translates to:
  /// **'Hiện {current}% · Mục tiêu {target}%'**
  String currentVsTarget(String current, int target);

  /// No description provided for @aboveTarget.
  ///
  /// In vi, this message translates to:
  /// **'Nhiều hơn mục tiêu {points} điểm %'**
  String aboveTarget(String points);

  /// No description provided for @belowTarget.
  ///
  /// In vi, this message translates to:
  /// **'Ít hơn mục tiêu {points} điểm %'**
  String belowTarget(String points);

  /// No description provided for @daysN.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày'**
  String daysN(int count);

  /// No description provided for @inDays.
  ///
  /// In vi, this message translates to:
  /// **' trong {count} ngày'**
  String inDays(int count);

  /// No description provided for @growthChartEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ sẽ hiện từ ngày thứ hai. Mỗi ngày bạn thêm hoặc cập nhật tài sản, app ghi lại tổng tài sản của ngày đó.'**
  String get growthChartEmpty;

  /// No description provided for @addAssetsForProfit.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản để xem lãi/lỗ của từng khoản.'**
  String get addAssetsForProfit;

  /// No description provided for @totalProfitLoss.
  ///
  /// In vi, this message translates to:
  /// **'Tổng lãi/lỗ'**
  String get totalProfitLoss;

  /// No description provided for @profitExplain.
  ///
  /// In vi, this message translates to:
  /// **'Lãi/lỗ là phần giá trị tăng/giảm do cập nhật giá (vàng, cổ phiếu, lãi tiết kiệm…), không tính tiền bạn tự nạp hoặc rút.'**
  String get profitExplain;

  /// No description provided for @principalShort.
  ///
  /// In vi, this message translates to:
  /// **'Gốc {amount}'**
  String principalShort(String amount);

  /// No description provided for @moneyIn.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ra'**
  String get moneyOut;

  /// No description provided for @monthlyChartEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản nạp/rút nào trong 6 tháng qua. Biểu đồ chỉ tính tiền thật vào/ra, không tính cập nhật giá.'**
  String get monthlyChartEmpty;

  /// No description provided for @monthYear.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthYear(int month, int year);

  /// No description provided for @monthShort.
  ///
  /// In vi, this message translates to:
  /// **'T{month}'**
  String monthShort(String month);

  /// No description provided for @plusMillions.
  ///
  /// In vi, this message translates to:
  /// **'+{count} tr'**
  String plusMillions(int count);

  /// No description provided for @priceChange.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch giá'**
  String get priceChange;

  /// No description provided for @allocationMustBe100.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tỷ trọng phải đúng 100% (đang là {sum}%).'**
  String allocationMustBe100(int sum);

  /// No description provided for @allocationCleared.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ tỷ trọng mục tiêu'**
  String get allocationCleared;

  /// No description provided for @allocationSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu tỷ trọng mục tiêu'**
  String get allocationSaved;

  /// No description provided for @reset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get reset;

  /// No description provided for @saveAllocation.
  ///
  /// In vi, this message translates to:
  /// **'Lưu tỷ trọng'**
  String get saveAllocation;

  /// No description provided for @allocationIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tỷ lệ bạn muốn giữ cho từng loại tài sản. App sẽ cảnh báo khi danh mục lệch quá 5 điểm % so với mục tiêu.'**
  String get allocationIntro;

  /// No description provided for @total.
  ///
  /// In vi, this message translates to:
  /// **'Tổng'**
  String get total;

  /// No description provided for @percentMissing.
  ///
  /// In vi, this message translates to:
  /// **'còn thiếu {percent}%'**
  String percentMissing(int percent);

  /// No description provided for @decreaseType.
  ///
  /// In vi, this message translates to:
  /// **'Giảm {type}'**
  String decreaseType(String type);

  /// No description provided for @increaseType.
  ///
  /// In vi, this message translates to:
  /// **'Tăng {type}'**
  String increaseType(String type);

  /// No description provided for @linkOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được trang. Kiểm tra trình duyệt trên máy.'**
  String get linkOpenFailed;

  /// No description provided for @loading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải'**
  String get loading;

  /// No description provided for @updateReady.
  ///
  /// In vi, this message translates to:
  /// **'Đã tải bản mới. Khởi động lại để cập nhật.'**
  String get updateReady;

  /// No description provided for @restartApp.
  ///
  /// In vi, this message translates to:
  /// **'Khởi động lại'**
  String get restartApp;

  /// No description provided for @sendFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý'**
  String get sendFeedback;

  /// No description provided for @sendFeedbackSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi hoặc đề xuất tính năng'**
  String get sendFeedbackSubtitle;

  /// No description provided for @appVersionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản'**
  String get appVersionTitle;

  /// No description provided for @copy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get copy;

  /// No description provided for @noMailApp.
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa có ứng dụng email. Hãy gửi tới {email}.'**
  String noMailApp(String email);

  /// No description provided for @feedbackMailSubject.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý FinVault {version}'**
  String feedbackMailSubject(String version);

  /// No description provided for @feedbackMailBody.
  ///
  /// In vi, this message translates to:
  /// **'Mình muốn góp ý:\n\n\nNếu là lỗi, các bước để gặp lỗi:\n\n\n---\nPhiên bản: {version}\nMáy: {device}'**
  String feedbackMailBody(String version, String device);

  /// No description provided for @goldTodayValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị theo giá hôm nay'**
  String get goldTodayValue;

  /// No description provided for @updateToTodayPrice.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật theo giá hôm nay'**
  String get updateToTodayPrice;

  /// No description provided for @goldUpToDate.
  ///
  /// In vi, this message translates to:
  /// **'Đã đúng theo giá hôm nay.'**
  String get goldUpToDate;

  /// No description provided for @goldUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật giá vàng'**
  String get goldUpdated;

  /// No description provided for @goldNoQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Nhập loại và số lượng vàng để cập nhật giá trị bằng một nút.'**
  String get goldNoQuantity;

  /// No description provided for @enterGoldQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số lượng vàng'**
  String get enterGoldQuantity;

  /// No description provided for @goldQuantityOutdated.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị đã thay đổi từ lần tính trước (nạp, rút hoặc sửa tay). Hãy kiểm tra lại số lượng vàng.'**
  String get goldQuantityOutdated;

  /// No description provided for @reenterGoldQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại số lượng'**
  String get reenterGoldQuantity;

  /// No description provided for @goldTypeNoPrice.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn giá hiện không có loại vàng này.'**
  String get goldTypeNoPrice;

  /// No description provided for @removeGoldQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ số lượng vàng'**
  String get removeGoldQuantity;

  /// No description provided for @searchTransactionsHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tài sản hoặc ghi chú...'**
  String get searchTransactionsHint;

  /// No description provided for @allMonths.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tháng'**
  String get allMonths;

  /// No description provided for @filterByMonth.
  ///
  /// In vi, this message translates to:
  /// **'Lọc theo tháng'**
  String get filterByMonth;

  /// No description provided for @netFlow.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch'**
  String get netFlow;

  /// No description provided for @quickDeposit.
  ///
  /// In vi, this message translates to:
  /// **'Nạp tiền'**
  String get quickDeposit;

  /// No description provided for @quickWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút tiền'**
  String get quickWithdraw;

  /// No description provided for @noFlowThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này chưa nạp hoặc rút'**
  String get noFlowThisMonth;

  /// No description provided for @newGoalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mục tiêu mới'**
  String get newGoalTitle;

  /// No description provided for @newGoalHint.
  ///
  /// In vi, this message translates to:
  /// **'Biết mỗi tháng cần để dành bao nhiêu'**
  String get newGoalHint;

  /// No description provided for @otherMonthsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Các tháng khác không có giao dịch.'**
  String get otherMonthsEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
