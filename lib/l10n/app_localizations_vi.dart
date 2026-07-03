// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Horizon';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonDelete => 'Xóa';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonEdit => 'Sửa';

  @override
  String commonComingSoon(String feature) {
    return '$feature — sắp ra mắt';
  }

  @override
  String get commonDismiss => 'Đóng';

  @override
  String get commonAJourney => 'Một hành trình';

  @override
  String get journeyGone => 'Hành trình này không còn ở đây nữa.';

  @override
  String get tabUniverse => 'Vũ trụ';

  @override
  String get tabDashboard => 'Tổng quan';

  @override
  String get tabSettings => 'Cài đặt';

  @override
  String get universeEmpty => 'Một bầu trời gần như trống rỗng.\nBắt đầu một hành trình để thắp ngôi sao đầu tiên.';

  @override
  String get dashboardTitle => 'Tổng quan';

  @override
  String get dashboardSubtitle => 'Một cái nhìn tĩnh lặng qua tất cả hành trình của bạn.';

  @override
  String get segmentOverview => 'Tổng quan';

  @override
  String get segmentJourneys => 'Hành trình';

  @override
  String get segmentMemories => 'Kỷ niệm';

  @override
  String get segmentFutureYou => 'Bạn tương lai';

  @override
  String get metricActive => 'Đang hoạt động';

  @override
  String get metricDormant => 'Tạm nghỉ';

  @override
  String get metricCompleted => 'Hoàn thành';

  @override
  String tendingJourneys(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bạn đang chăm sóc $count hành trình.',
    );
    return '$_temp0';
  }

  @override
  String lastVisited(String date) {
    return 'Ghé thăm lần cuối $date';
  }

  @override
  String get notVisitedYet => 'Chưa ghé thăm';

  @override
  String get memoriesEmpty => 'Kỷ niệm sẽ xuất hiện ở đây khi một khoảnh khắc đáng để giữ lại.';

  @override
  String get futureYouEmpty => 'Viết một điều nhỏ cho một phiên bản tương lai của bạn.';

  @override
  String capsuleOpens(String status, String date) {
    return '$status · mở $date';
  }

  @override
  String get goalStatusActive => 'Đang hoạt động';

  @override
  String get goalStatusDormant => 'Tạm nghỉ';

  @override
  String get goalStatusCompleted => 'Hoàn thành';

  @override
  String get goalStatusClosedChapter => 'Khép lại chương';

  @override
  String get capsuleStatusScheduled => 'Đã lên lịch';

  @override
  String get capsuleStatusReadyToOpen => 'Sẵn sàng để mở';

  @override
  String get capsuleStatusOpened => 'Đã mở';

  @override
  String get capsuleStatusArchived => 'Đã lưu trữ';

  @override
  String get moodCalm => 'Bình yên';

  @override
  String get moodHopeful => 'Hy vọng';

  @override
  String get moodTired => 'Mệt mỏi';

  @override
  String get moodProud => 'Tự hào';

  @override
  String get moodUnsure => 'Bối rối';

  @override
  String get starStateNebula => 'Một tinh vân đang tụ lại';

  @override
  String get starStateGathering => 'Ánh sáng đang tụ lại';

  @override
  String get starStateCore => 'Một lõi sao đang hình thành';

  @override
  String get starStateFirstLight => 'Ánh sáng đầu tiên đang hình thành';

  @override
  String get starStateYoungStar => 'Một ngôi sao trẻ, đang tỏa sáng';

  @override
  String get goalMenuLetRest => 'Để nó nghỉ ngơi (tạm nghỉ)';

  @override
  String get goalMenuMarkCompleted => 'Đánh dấu hoàn thành';

  @override
  String get goalMenuCloseChapter => 'Khép lại chương này';

  @override
  String get segmentJourney => 'Hành trình';

  @override
  String get segmentGoalDashboard => 'Chi tiết';

  @override
  String get createGoalTitle => 'Bắt đầu một hành trình mới';

  @override
  String get createSectionWhat => 'Bạn đang bắt đầu điều gì?';

  @override
  String get createHintName => 'Đặt tên cho hành trình này';

  @override
  String get createSectionWhy => 'Vì sao điều này quan trọng?';

  @override
  String get createHintReason => 'Lý do bạn mang theo điều này';

  @override
  String get createSectionMeasure => 'Bạn sẽ đo lường nó thế nào?';

  @override
  String get createSectionMeasureSub => 'Tùy chọn — mỗi hành trình được tính theo cách riêng.';

  @override
  String get createHintCustomUnit => 'Đặt tên đơn vị của bạn (ví dụ: chương)';

  @override
  String get createTargetHint => 'Mục tiêu';

  @override
  String createInUnit(String unit) {
    return 'theo $unit';
  }

  @override
  String get createSectionLetter => 'Một lá thư cho bạn tương lai';

  @override
  String get createSectionLetterSub => 'Tùy chọn — một ghi chú nhỏ, niêm phong cho sau này.';

  @override
  String get createHintLetter => 'Gửi tôi của tương lai…';

  @override
  String get createSectionStar => 'Chọn ngôi sao của bạn';

  @override
  String get createButton => 'Tạo sao';

  @override
  String get unitPages => 'Trang';

  @override
  String get unitBooks => 'Cuốn';

  @override
  String get unitMoney => '₫';

  @override
  String get unitKm => 'km';

  @override
  String get unitSessions => 'Buổi';

  @override
  String get unitDays => 'Ngày';

  @override
  String get unitTimes => 'Lần';

  @override
  String get unitCustom => 'Tùy chỉnh…';

  @override
  String checkInVisiting(String title) {
    return 'Đang ghé thăm $title';
  }

  @override
  String get checkInPrompt => 'Cảm giác khi ở đây thế nào?';

  @override
  String get checkInNoteHint => 'Để lại một ghi chú ngắn (tùy chọn)';

  @override
  String get checkInKeepMemory => 'Giữ lại như một Kỷ niệm sống';

  @override
  String get checkInMemoryHint => 'Một khoảnh khắc đáng để giữ';

  @override
  String get checkInComplete => 'Hoàn tất lần ghé thăm';

  @override
  String get checkInProgressLabel => 'Tiến độ lần ghé thăm này (tùy chọn)';

  @override
  String get checkInProgressHint => 'ví dụ: 25';

  @override
  String get sectionLightCapsule => 'Viên nang ánh sáng';

  @override
  String get sectionLivingMemories => 'Kỷ niệm sống';

  @override
  String get sectionMilestones => 'Cột mốc';

  @override
  String get milestonesEmpty => 'Chưa có cột mốc nào — con đường vẫn có thể rộng mở.';

  @override
  String capsuleOpensOn(String date) {
    return 'Mở vào $date';
  }

  @override
  String get visitThisStar => 'Ghé thăm ngôi sao này';

  @override
  String get holdToVisit => 'Giữ để ghé thăm';

  @override
  String get progressHistoryHeader => 'Lịch sử tiến độ';

  @override
  String get checkInHistoryHeader => 'Lịch sử ghé thăm';

  @override
  String get statStatus => 'Trạng thái';

  @override
  String get statVisits => 'Lượt thăm';

  @override
  String get statMilestones => 'Cột mốc';

  @override
  String get noVisitsYet => 'Chưa có lượt ghé thăm nào.';

  @override
  String get visited => 'Đã ghé thăm';

  @override
  String get noProgressLogged => 'Chưa ghi nhận tiến độ nào.';

  @override
  String get updateProgress => 'Cập nhật tiến độ';

  @override
  String get howMuchAdded => 'Bạn đã thêm bao nhiêu?';

  @override
  String get logProgress => 'Ghi nhận tiến độ';

  @override
  String newTotalWithTarget(String current, String target, String unit) {
    return 'Tổng mới: $current / $target $unit';
  }

  @override
  String newTotal(String current, String unit) {
    return 'Tổng mới: $current $unit';
  }

  @override
  String get editEntry => 'Sửa mục này';

  @override
  String get negativeCorrectionHint => 'Dùng số âm để chỉnh lại nếu đếm dư.';

  @override
  String get deleteEntryTitle => 'Xóa mục này?';

  @override
  String get deleteEntryBody => 'Tổng của mục tiêu sẽ được tính lại mà không có mục này.';

  @override
  String get settingsAccount => 'Tài khoản';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsWidgets => 'Tiện ích';

  @override
  String get settingsPrivacy => 'Quyền riêng tư';

  @override
  String get settingsExportData => 'Xuất dữ liệu';

  @override
  String get settingsPremium => 'Premium';

  @override
  String get settingsAbout => 'Về Horizon';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get languageSystemDefault => 'Theo hệ thống';

  @override
  String get languageEnglish => 'Tiếng Anh';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get atmosphereTitle => 'Bầu khí quyển';

  @override
  String get atmosphereSubtitle => 'Sắc thái bầu trời của bạn';

  @override
  String get atmosphereDeepSpace => 'Không gian sâu thẳm';

  @override
  String get atmosphereWarmNebula => 'Tinh vân ấm áp';

  @override
  String get atmosphereBlueAurora => 'Cực quang xanh';

  @override
  String get atmosphereQuietDawn => 'Bình minh tĩnh lặng';

  @override
  String get atmosphereGoldenMemory => 'Ký ức vàng';

  @override
  String dateShort(String month, int day, int year) {
    return '$day thg $month, $year';
  }

  @override
  String get monthJan => 'Th01';

  @override
  String get monthFeb => 'Th02';

  @override
  String get monthMar => 'Th03';

  @override
  String get monthApr => 'Th04';

  @override
  String get monthMay => 'Th05';

  @override
  String get monthJun => 'Th06';

  @override
  String get monthJul => 'Th07';

  @override
  String get monthAug => 'Th08';

  @override
  String get monthSep => 'Th09';

  @override
  String get monthOct => 'Th10';

  @override
  String get monthNov => 'Th11';

  @override
  String get monthDec => 'Th12';
}
