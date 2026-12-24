// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageSystem => 'Same as phone';

  @override
  String get languageTitle => 'Language';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String pleaseEnter(String field) {
    return 'Please enter $field';
  }

  @override
  String get pleaseEnterAmount => 'Please enter an amount';

  @override
  String get amountMustBePositive => 'Amount must be greater than 0';

  @override
  String get errSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errPermissionDenied =>
      'You don\'t have access to this data. Try signing in again.';

  @override
  String get errNoConnection =>
      'Can\'t reach the server. Check your Internet connection and try again.';

  @override
  String get errNotFound =>
      'This data no longer exists. It may have been deleted.';

  @override
  String get errOverloaded => 'The service is busy. Please try again later.';

  @override
  String get errSaveFailed =>
      'Something went wrong while saving. Please try again.';

  @override
  String get willSyncLater => 'It will sync when you\'re back online.';

  @override
  String get loadFailedTitle => 'Couldn\'t load data';

  @override
  String get loadFailedMessage =>
      'Check your Internet connection and tap Retry.';

  @override
  String get deleteQuestion => 'Delete?';

  @override
  String deleteConfirm(String item) {
    return 'Delete \"$item\"? This can\'t be undone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardMessage =>
      'What you entered hasn\'t been saved. Are you sure you want to leave?';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get pickDate => 'Select date';

  @override
  String get choose => 'Select';

  @override
  String get dateLabel => 'Date';

  @override
  String get dateInvalid => 'Invalid date';

  @override
  String get dateOutOfRange => 'Date out of range';

  @override
  String get notSelected => 'Not selected';

  @override
  String get clearDate => 'Clear date';

  @override
  String get navDashboard => 'Overview';

  @override
  String get navAssets => 'Assets';

  @override
  String get navGoals => 'Goals';

  @override
  String get navSettings => 'Settings';

  @override
  String get assetType_cash => 'Cash';

  @override
  String get assetType_savings => 'Savings';

  @override
  String get assetType_gold => 'Gold';

  @override
  String get assetType_stock => 'Stocks';

  @override
  String get assetType_crypto => 'Crypto';

  @override
  String get assetType_realEstate => 'Real estate';

  @override
  String get assetType_other => 'Other';

  @override
  String get txDeposit => 'Deposit';

  @override
  String get txWithdraw => 'Withdraw';

  @override
  String get txAdjust => 'Price change';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String reminderLabel(int day, String time) {
    return 'Day $day of every month, $time';
  }

  @override
  String get errPriceUnreadable => 'The price data couldn\'t be read.';

  @override
  String get errPriceBusy =>
      'The price source is busy. Please try again in a few minutes.';

  @override
  String get notifChannelName => 'Savings reminder';

  @override
  String get notifChannelDesc =>
      'Monthly reminder to update assets and savings';

  @override
  String get notifTitle => 'Time to save';

  @override
  String get notifBody =>
      'Open FinVault to record this month\'s savings and update your asset values.';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get emailInvalid => 'Invalid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get pleaseRepeatPassword => 'Please re-enter your password';

  @override
  String get passwordMismatch => 'Passwords don\'t match';

  @override
  String get adjustNote => 'Value updated';

  @override
  String get errProfileNotSaved =>
      'Your account was created, but the profile couldn\'t be saved. Please try again later.';

  @override
  String get errCurrentPasswordWrong => 'The current password is incorrect.';

  @override
  String get errPasswordWrong => 'Incorrect password.';

  @override
  String get errGoogleAccountMismatch =>
      'The Google account you picked isn\'t the one you\'re signed in with.';

  @override
  String get errGoogleNotConfigured =>
      'Google sign-in isn\'t set up for this app.';

  @override
  String get errGoogleInterrupted =>
      'Google sign-in was interrupted. Please try again.';

  @override
  String get errGooglePickerUnavailable =>
      'Couldn\'t open the Google account picker on this device.';

  @override
  String get errGoogleFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get errEmailInvalid => 'Invalid email.';

  @override
  String get errWrongCredentials => 'Incorrect email or password.';

  @override
  String get errEmailInUse => 'This email is already registered.';

  @override
  String get errWeakPassword =>
      'Password is too weak. Use at least 6 characters.';

  @override
  String get errTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errRequiresRecentLogin =>
      'Please sign out, sign in again, and try once more.';

  @override
  String get errNoNetwork =>
      'No network connection. Check your Internet and try again.';

  @override
  String get errUserDisabled => 'This account has been disabled.';

  @override
  String get errProviderDisabled =>
      'This sign-in method isn\'t enabled. Please contact support.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get errUseEmailPassword =>
      'This email is registered with a password. Please sign in with your email and password.';

  @override
  String get resetSent =>
      'If this email is registered, you\'ll receive a password reset email. Check your Spam folder too.';

  @override
  String get forgotSubtitle =>
      'Enter the email you registered with. We\'ll send you a link to set a new password.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get sendResetEmail => 'Send reset email';

  @override
  String get email => 'Email';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to keep managing your assets.';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get registerNow => 'Sign up now';

  @override
  String get createAccount => 'Create account';

  @override
  String get registerSubtitle =>
      'Start tracking your savings in just a minute.';

  @override
  String get fullName => 'Full name';

  @override
  String get atLeast6Chars => 'At least 6 characters';

  @override
  String get repeatPassword => 'Re-enter password';

  @override
  String get or => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOutMessage => 'You\'ll need to sign in again to use the app.';

  @override
  String get signOut => 'Sign out';

  @override
  String get appearance => 'Appearance';

  @override
  String get sectionReminders => 'Reminders';

  @override
  String get sectionData => 'Data';

  @override
  String get sectionInfo => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get sectionAccount => 'Account';

  @override
  String get changeDisplayName => 'Change display name';

  @override
  String get noName => 'No name yet';

  @override
  String get changePassword => 'Change password';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and all data';

  @override
  String get emailVerified => 'Email verified';

  @override
  String get themeTileTitle => 'Light/dark mode';

  @override
  String get nameChanged => 'Display name changed';

  @override
  String get save => 'Save';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get currentPassword => 'Current password';

  @override
  String get pleaseEnterCurrentPassword => 'Please enter your current password';

  @override
  String get newPassword => 'New password';

  @override
  String get newPasswordSame =>
      'The new password must be different from the current one';

  @override
  String get repeatNewPassword => 'Re-enter new password';

  @override
  String get accountDeleted => 'Your account and all data have been deleted.';

  @override
  String get deleteAccountQuestion => 'Delete account?';

  @override
  String get deleteAccountWarning =>
      'All your assets, transactions, goals and history will be permanently deleted and can\'t be recovered.';

  @override
  String get deleteAccountGoogleHint =>
      'Tap \"Delete forever\" and pick your Google account again to confirm.';

  @override
  String get enterPasswordToConfirm => 'Enter your password to confirm';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get exportNoData => 'There\'s no data to export yet.';

  @override
  String exportSubject(String date) {
    return 'FinVault data $date';
  }

  @override
  String get exportFileAssets => 'finvault_assets';

  @override
  String get exportFileTransactions => 'finvault_transactions';

  @override
  String get exportFileGoals => 'finvault_goals';

  @override
  String get exportFailed => 'Couldn\'t export the data. Please try again.';

  @override
  String get exportTitle => 'Export data to CSV';

  @override
  String get exportSubtitle => 'Assets, transactions, goals';

  @override
  String get reminderOff => 'Savings reminder turned off';

  @override
  String reminderWillRemind(String when) {
    return 'Will remind you on $when';
  }

  @override
  String get notifPermissionDenied =>
      'FinVault isn\'t allowed to send notifications. Turn them on in phone Settings → Apps → FinVault → Notifications.';

  @override
  String get reminderTitle => 'Monthly savings reminder';

  @override
  String get reminderIsOff => 'Off';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderSchedule => 'Savings reminder schedule';

  @override
  String get dayOfMonth => 'Day of month';

  @override
  String dayN(int day) {
    return 'Day $day';
  }

  @override
  String get dayRangeHint => 'Only days 1–28 so every month gets a reminder.';

  @override
  String get csvName => 'Name';

  @override
  String get csvType => 'Type';

  @override
  String get csvValue => 'Value (VND)';

  @override
  String get csvUpdated => 'Updated';

  @override
  String get csvNote => 'Note';

  @override
  String get csvDate => 'Date';

  @override
  String get csvAsset => 'Asset';

  @override
  String get csvAmount => 'Amount (VND)';

  @override
  String get csvSigned => 'Signed (VND)';

  @override
  String get csvTarget => 'Target (VND)';

  @override
  String get csvSaved => 'Saved (VND)';

  @override
  String get csvProgress => 'Progress (%)';

  @override
  String get csvDeadline => 'Deadline';

  @override
  String get valueHistory => 'Value over time';

  @override
  String transactionsCount(int count) {
    return 'Transactions ($count)';
  }

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get assetNoTxHint =>
      'Deposits, withdrawals and value updates will show up here.';

  @override
  String get editAsset => 'Edit asset';

  @override
  String updatedWhen(String when) {
    return 'Updated $when';
  }

  @override
  String get currentValue => 'Current value';

  @override
  String get principal => 'Principal';

  @override
  String get profitLoss => 'Profit/loss';

  @override
  String get assetChartEmpty =>
      'The chart appears once this asset has transactions or value updates.';

  @override
  String get now => 'Now';

  @override
  String get assetUpdated => 'Asset updated';

  @override
  String get assetAdded => 'Asset added';

  @override
  String get addAsset => 'Add asset';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get assetNameLower => 'the asset name';

  @override
  String get assetDeleted => 'Asset and its transactions deleted';

  @override
  String get deleteAsset => 'Delete asset';

  @override
  String get assetType => 'Asset type';

  @override
  String get assetName => 'Asset name';

  @override
  String get assetNameHint => 'e.g. Vietcombank savings';

  @override
  String get useGoldPrice => 'Use today\'s gold price';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get assetNoteHint => 'e.g. interest rate, term, quantity';

  @override
  String get sortValueDesc => 'Highest value';

  @override
  String get sortRecent => 'Recently updated';

  @override
  String get sortNameAsc => 'Name A–Z';

  @override
  String get searchAssetsHint => 'Search assets or notes...';

  @override
  String get goldAndRates => 'Gold & exchange rates';

  @override
  String get closeSearch => 'Close search';

  @override
  String get search => 'Search';

  @override
  String get sort => 'Sort';

  @override
  String get totalValue => 'Total value';

  @override
  String totalOfType(String type) {
    return 'Total $type';
  }

  @override
  String percentOfPortfolio(String percent) {
    return '$percent% of portfolio';
  }

  @override
  String assetsCountSorted(int count, String sort) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assets',
      one: '1 asset',
    );
    return '$_temp0 · Sort: $sort';
  }

  @override
  String allCount(int count) {
    return 'All ($count)';
  }

  @override
  String get noAssetsYet => 'No assets yet';

  @override
  String get noMatchingAssets => 'No matching assets';

  @override
  String get noAssetsHint => 'Tap \"Add asset\" to start tracking.';

  @override
  String get noMatchHint => 'Try a different keyword or clear the filter.';

  @override
  String get viewAll => 'View all';

  @override
  String profitLine(String amount) {
    return 'Profit $amount';
  }

  @override
  String lossLine(String amount) {
    return 'Loss $amount';
  }

  @override
  String get goldPerTael => 'Gold prices (per tael)';

  @override
  String get vcbRates => 'Vietcombank exchange rates';

  @override
  String get marketSourceNote =>
      'Sources: vang.today (gold), Vietcombank (exchange rates). Prices are for reference only and may differ from actual trading prices. Pull down to refresh.';

  @override
  String get priceLoadFailed => 'Couldn\'t get prices. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get buyPrice => 'Buy';

  @override
  String get sellPrice => 'Sell';

  @override
  String get worldGold => 'World gold';

  @override
  String get transferBuy => 'Transfer buy';

  @override
  String get currencyConverter => 'Currency converter';

  @override
  String get amount => 'Amount';

  @override
  String get currency => 'Currency';

  @override
  String get approximately => 'About';

  @override
  String get goldPriceLoadFailed => 'Couldn\'t get the gold price.';

  @override
  String get noPriceData => 'The price source has no data right now.';

  @override
  String get goldType => 'Gold type';

  @override
  String get quantity => 'Quantity';

  @override
  String get chiUnit => 'chỉ';

  @override
  String get taelToChi => '1 tael (lượng) = 10 chỉ';

  @override
  String buyPricePerTael(String price) {
    return 'Buy price $price/tael';
  }

  @override
  String get close => 'Close';

  @override
  String get useThisAmount => 'Use this amount';

  @override
  String get goldSjcBar => 'SJC gold bar';

  @override
  String get goldSjcRing => 'SJC 9999 ring';

  @override
  String get goldDojiHcm => 'DOJI Ho Chi Minh City';

  @override
  String get goldDojiHn => 'DOJI Hanoi';

  @override
  String get curUSD => 'US dollar';

  @override
  String get curEUR => 'Euro';

  @override
  String get curJPY => 'Japanese yen';

  @override
  String get curCNY => 'Chinese yuan';

  @override
  String get curKRW => 'South Korean won';

  @override
  String get curGBP => 'British pound';

  @override
  String get curAUD => 'Australian dollar';

  @override
  String get curSGD => 'Singapore dollar';

  @override
  String get curTHB => 'Thai baht';

  @override
  String maxWithdraw(String amount) {
    return 'You can withdraw at most $amount';
  }

  @override
  String get nothingToWithdraw => 'This asset has nothing left to withdraw';

  @override
  String minDeposit(String amount) {
    return 'You need to deposit at least $amount because money was withdrawn later';
  }

  @override
  String get transactionUpdated => 'Transaction updated';

  @override
  String get transactionAdded => 'Transaction added';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get cantDeleteWithdrawn =>
      'Can\'t delete: this money was withdrawn later. Delete or edit that withdrawal first.';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get deleteTransaction => 'Delete transaction';

  @override
  String get saveTransaction => 'Save transaction';

  @override
  String get noAssetsAddFirst =>
      'Add an asset first, then deposit or withdraw money.';

  @override
  String get chooseAsset => 'Choose an asset';

  @override
  String get pleaseChooseAsset => 'Please choose an asset';

  @override
  String get transactionDate => 'Transaction date';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String get moneyInThisMonth => 'Money in this month';

  @override
  String get moneyOutThisMonth => 'Money out this month';

  @override
  String get netThisMonth => 'Net this month';

  @override
  String get noMatchingTransactions => 'No matching transactions';

  @override
  String get noTxHint => 'Tap \"Add transaction\" to record your cash flow.';

  @override
  String get assetsLoadFailed => 'Couldn\'t load assets. Please try again.';

  @override
  String get edit => 'Edit';

  @override
  String get editOrDeleteTransaction => 'Edit or delete transaction';

  @override
  String get autoTxExplain =>
      'This transaction was created automatically when you changed the asset\'s value. To change it, edit the value under Assets.';

  @override
  String get valueChangeTitle => 'Why did the value change?';

  @override
  String valueChangeRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get reasonPriceUp => 'Price went up';

  @override
  String get reasonPriceDown => 'Price went down';

  @override
  String get reasonPriceHint =>
      'Counts as profit/loss, e.g. gold, stocks, savings interest';

  @override
  String get reasonMoneyIn => 'I added money';

  @override
  String get reasonMoneyOut => 'I withdrew or spent some';

  @override
  String get reasonMoneyHint => 'Counts as money in/out, not profit/loss';

  @override
  String get reasonMistake => 'Fixing a wrong number';

  @override
  String get reasonMistakeHint => 'Only corrects the value, no profit/loss';

  @override
  String get notProfitAction => 'Don\'t count as profit/loss';

  @override
  String get notProfitTitle => 'Don\'t count as profit/loss?';

  @override
  String notProfitMessage(String amount) {
    return 'Choose this if $amount only came from fixing a wrong number. The asset keeps its value and this entry is removed from the history.';
  }

  @override
  String get notProfitConfirm => 'Remove from profit/loss';

  @override
  String get notProfitDone => 'Removed from profit/loss';

  @override
  String get goalUpdated => 'Goal updated';

  @override
  String get goalAdded => 'Goal added';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get addGoal => 'Add goal';

  @override
  String get goalNameLower => 'the goal name';

  @override
  String get goalDeleted => 'Goal deleted';

  @override
  String get previewEnterTarget => 'Enter a target amount to see a suggestion.';

  @override
  String get previewDone => 'You\'ve saved enough for this goal!';

  @override
  String previewOverdue(String amount) {
    return 'The deadline has passed and $amount is still missing. Pick a new deadline to see how much to save each month.';
  }

  @override
  String previewNoDeadline(String amount) {
    return '$amount to go. Pick a deadline to see how much to save each month.';
  }

  @override
  String previewMonthly(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'Save $amount a month for $_temp0.';
  }

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get goalName => 'Goal name';

  @override
  String get goalNameHint => 'e.g. Buy a motorbike';

  @override
  String get goalTarget => 'Target amount';

  @override
  String get savedSoFar => 'Saved so far';

  @override
  String get linkedSavedHelper =>
      'Updates automatically with the asset\'s value whenever you deposit, withdraw or change its value.';

  @override
  String get deadlineOptional => 'Deadline (optional)';

  @override
  String get noDeadline => 'No deadline';

  @override
  String get projectedProgress => 'Projected progress';

  @override
  String get linkAssetOptional => 'Fund from an asset (optional)';

  @override
  String get noLinkManual => 'Not linked, enter the amount yourself';

  @override
  String get noGoalsYet => 'No goals yet';

  @override
  String get noGoalsHint => 'Set a goal to see how much to save each month.';

  @override
  String inProgressCount(int count) {
    return 'In progress ($count)';
  }

  @override
  String completedCount(int count) {
    return 'Completed ($count)';
  }

  @override
  String get saved => 'Saved';

  @override
  String ofTarget(String amount) {
    return 'of $amount';
  }

  @override
  String goalsCompletedRatio(int done, int total) {
    return '$done/$total goals completed';
  }

  @override
  String deadlineOn(String date) {
    return 'Deadline $date';
  }

  @override
  String linkedToAsset(String name) {
    return 'Linked to $name';
  }

  @override
  String get completed => 'Done';

  @override
  String remainingAmount(String amount) {
    return '$amount to go';
  }

  @override
  String overdueHint(String amount) {
    return 'Overdue, $amount still missing. Consider moving the deadline.';
  }

  @override
  String missingAmount(String amount) {
    return '$amount still missing';
  }

  @override
  String saveMonthlyToMeet(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'Save $amount/month for $_temp0 to meet the deadline';
  }

  @override
  String get savingsReminders => 'Savings reminders';

  @override
  String get remindersSubtitle =>
      'Track your goals and this month\'s cash flow.';

  @override
  String get noNewReminders => 'No new reminders';

  @override
  String get noActiveGoals => 'No goals in progress.';

  @override
  String get setMonthlyReminder => 'Set a monthly reminder';

  @override
  String get allocation => 'Asset allocation';

  @override
  String get goalsInProgress => 'Goals in progress';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get firstTxHint => 'Record your first deposit or withdrawal.';

  @override
  String overdueShort(String amount) {
    return 'Overdue · $amount still missing';
  }

  @override
  String shouldSaveMonthly(String amount) {
    return 'Save $amount/month';
  }

  @override
  String get goodMorning => 'Good morning,';

  @override
  String get goodAfternoon => 'Good afternoon,';

  @override
  String get goodEvening => 'Good evening,';

  @override
  String get there => 'there';

  @override
  String get remindersTooltip => 'Reminders & notifications';

  @override
  String flowThisMonth(String amount) {
    return '$amount this month';
  }

  @override
  String get netWorth => 'Net worth';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get reports => 'Reports';

  @override
  String get trendFlat => 'Net worth unchanged over 30 days';

  @override
  String trendUp(String amount) {
    return 'Net worth up $amount over 30 days';
  }

  @override
  String trendDown(String amount) {
    return 'Net worth down $amount over 30 days';
  }

  @override
  String get noAllocationData => 'No allocation data yet';

  @override
  String get noAllocationHint => 'Add assets to see your portfolio breakdown.';

  @override
  String groupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String driftWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count asset types are',
      one: '1 asset type is',
    );
    return '$_temp0 off target allocation';
  }

  @override
  String get compoundCalculator => 'Compound interest calculator';

  @override
  String get initialAmount => 'Initial amount';

  @override
  String get monthlyContribution => 'Monthly contribution';

  @override
  String get annualRate => 'Annual interest rate';

  @override
  String get percentPerYear => '%/year';

  @override
  String get rateRangeError => 'Enter a number from 0 to 100';

  @override
  String get duration => 'Duration';

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get byYear => 'Year by year';

  @override
  String get compoundNote =>
      'Interest compounds monthly and contributions are added at the end of each month. Results are for reference only and exclude taxes, fees and inflation.';

  @override
  String afterYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count years',
      one: 'After 1 year',
    );
    return '$_temp0 you\'ll have';
  }

  @override
  String get interest => 'Interest';

  @override
  String yearN(int year) {
    return 'Year $year';
  }

  @override
  String principalAndInterest(String principal, String interest) {
    return 'Principal $principal · Interest $interest';
  }

  @override
  String get netWorthGrowth => 'Net worth growth';

  @override
  String get profitByAsset => 'Profit/loss by asset';

  @override
  String get targetAllocation => 'Target allocation';

  @override
  String get tools => 'Tools';

  @override
  String get compoundTeaser =>
      'How much will monthly saving grow to in a few years?';

  @override
  String get marketTeaser => 'SJC, DOJI, PNJ gold prices and Vietcombank rates';

  @override
  String get monthlyStats => 'Monthly statistics';

  @override
  String get noTargetYet => 'No target allocation yet';

  @override
  String get noTargetHint =>
      'e.g. keep 40% gold and 60% savings. The app will tell you when your portfolio drifts from it.';

  @override
  String get setTarget => 'Set allocation';

  @override
  String get addAssetsToCompare =>
      'Add assets to compare with your target allocation.';

  @override
  String driftOverFive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count asset types are',
      one: '1 asset type is',
    );
    return '$_temp0 more than 5 percentage points off target. Consider rebalancing.';
  }

  @override
  String get onTarget => 'Your portfolio is close to the target allocation.';

  @override
  String currentVsTarget(String current, int target) {
    return 'Now $current% · Target $target%';
  }

  @override
  String aboveTarget(String points) {
    return '$points points above target';
  }

  @override
  String belowTarget(String points) {
    return '$points points below target';
  }

  @override
  String daysN(int count) {
    return '$count days';
  }

  @override
  String inDays(int count) {
    return ' over $count days';
  }

  @override
  String get growthChartEmpty =>
      'The chart appears from the second day. Each day you add or update assets, the app records that day\'s net worth.';

  @override
  String get addAssetsForProfit =>
      'Add assets to see the profit or loss of each one.';

  @override
  String get totalProfitLoss => 'Total profit/loss';

  @override
  String get profitExplain =>
      'Profit/loss is the change in value from price updates (gold, stocks, savings interest…), not money you deposit or withdraw.';

  @override
  String principalShort(String amount) {
    return 'Principal $amount';
  }

  @override
  String get moneyIn => 'Money in';

  @override
  String get moneyOut => 'Money out';

  @override
  String get monthlyChartEmpty =>
      'No deposits or withdrawals in the last 6 months. The chart only counts real money in/out, not price updates.';

  @override
  String monthYear(int month, int year) {
    return '$month/$year';
  }

  @override
  String monthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      'other': 'Dec',
    });
    return '$_temp0';
  }

  @override
  String plusMillions(int count) {
    return '+${count}M';
  }

  @override
  String get priceChange => 'Price change';

  @override
  String allocationMustBe100(int sum) {
    return 'The total must be exactly 100% (currently $sum%).';
  }

  @override
  String get allocationCleared => 'Target allocation cleared';

  @override
  String get allocationSaved => 'Target allocation saved';

  @override
  String get reset => 'Reset';

  @override
  String get saveAllocation => 'Save allocation';

  @override
  String get allocationIntro =>
      'Choose the share you want for each asset type. The app warns you when your portfolio drifts more than 5 percentage points from it.';

  @override
  String get total => 'Total';

  @override
  String percentMissing(int percent) {
    return '$percent% to go';
  }

  @override
  String decreaseType(String type) {
    return 'Decrease $type';
  }

  @override
  String increaseType(String type) {
    return 'Increase $type';
  }

  @override
  String get linkOpenFailed =>
      'Couldn\'t open the page. Check the browser on your phone.';

  @override
  String get loading => 'Loading';

  @override
  String get updateReady => 'New version downloaded. Restart to update.';

  @override
  String get restartApp => 'Restart';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get sendFeedbackSubtitle => 'Report a bug or suggest a feature';

  @override
  String get appVersionTitle => 'Version';

  @override
  String get copy => 'Copy';

  @override
  String noMailApp(String email) {
    return 'No email app found. Please write to $email.';
  }

  @override
  String feedbackMailSubject(String version) {
    return 'FinVault feedback $version';
  }

  @override
  String feedbackMailBody(String version, String device) {
    return 'My feedback:\n\n\nIf it is a bug, steps to reproduce:\n\n\n---\nVersion: $version\nDevice: $device';
  }

  @override
  String get goldTodayValue => 'Value at today\'s price';

  @override
  String get updateToTodayPrice => 'Update to today\'s price';

  @override
  String get goldUpToDate => 'Already at today\'s price.';

  @override
  String get goldUpdated => 'Gold value updated';

  @override
  String get goldNoQuantity =>
      'Enter the gold type and quantity to update its value with one tap.';

  @override
  String get enterGoldQuantity => 'Enter gold quantity';

  @override
  String get goldQuantityOutdated =>
      'The value has changed since it was last calculated (deposit, withdrawal or manual edit). Please check the gold quantity.';

  @override
  String get reenterGoldQuantity => 'Re-enter quantity';

  @override
  String get goldTypeNoPrice =>
      'No price is available for this gold type right now.';

  @override
  String get removeGoldQuantity => 'Remove gold quantity';

  @override
  String get searchTransactionsHint => 'Search assets or notes...';

  @override
  String get allMonths => 'All months';

  @override
  String get filterByMonth => 'Filter by month';

  @override
  String get netFlow => 'Net';

  @override
  String get quickDeposit => 'Deposit';

  @override
  String get quickWithdraw => 'Withdraw';

  @override
  String get noFlowThisMonth => 'No deposits or withdrawals this month';

  @override
  String get newGoalTitle => 'Set a new goal';

  @override
  String get newGoalHint => 'See how much to save each month';

  @override
  String get otherMonthsEmpty => 'No transactions in the other months.';
}
