abstract final class S {
  static const appName = "Tổ Ấm";
  static const appTagline = "Giữ ấm tổ ấm, giữ vững chi tiêu";
  static const signInGoogle = "Đăng nhập bằng Google";
  static const signInHint =
      "Đăng nhập để đồng bộ dữ liệu với\u{00A0}gia\u{00A0}đình.";
  static const missingConfig =
      "Chưa cấu hình Supabase. Chạy với --dart-define=SUPABASE_URL và SUPABASE_ANON_KEY.";

  // Email/Password Auth
  static const emailLabel = "Email";
  static const emailPlaceholder = "ban@email.com";
  static const emailPlaceholderSignIn = "ví dụ: ban@email.com";
  static const passwordLabel = "Mật khẩu";
  static const passwordPlaceholder = "••••••••";
  static const passwordPlaceholder8 = "Ít nhất 8 ký tự";
  static const passwordNewLabel = "Mật khẩu mới";
  static const passwordConfirmLabel = "Nhập lại mật khẩu";
  static const passwordConfirmLabelShort = "Nhập lại";
  static const passwordConfirmPlaceholder = "Nhập lại mật khẩu";
  static const passwordConfirmNewPlaceholder = "Nhập lại mật khẩu mới";
  static const passwordNewPlaceholder = "Ít nhất 8 ký tự";
  static const forgotPassword = "Quên mật khẩu?";
  static const signIn = "Đăng nhập";
  static const signInLoading = "Đang đăng nhập…";
  static const joinInviteBanner =
      "Bạn được mời vào một nhà. Đăng nhập hoặc tạo tài khoản để vào nhà.";
  static const createAccount = "Tạo tài khoản";
  static const createAccountLoading = "Đang tạo tài khoản…";
  static const noAccount = "Chưa có tài khoản?";
  static const hasAccount = "Đã có tài khoản?";
  static const backToSignIn = "‹ Đăng nhập";
  static const orDivider = "hoặc";
  static const showPassword = "Hiện mật khẩu";
  static const hidePassword = "Ẩn mật khẩu";

  // Error messages
  static const errorInvalidEmail = "Email chưa đúng định dạng.";
  static const errorInvalidCredentials = "Email hoặc mật khẩu chưa đúng.";
  static const errorEmailExists = "Email này đã có tài khoản. Hãy đăng nhập.";
  static const errorPasswordTooShort = "Mật khẩu cần ít nhất 8 ký tự.";
  static const errorPasswordMismatch = "Hai mật khẩu chưa khớp.";
  static const errorNetwork = "Không kết nối được. Kiểm tra mạng rồi thử lại.";
  static const errorRateLimit = "Thử lại sau ít phút.";
  static const errorGeneric = "Có lỗi xảy ra. Vui lòng thử lại.";

  // Forgot password
  static const forgotPasswordTitle = "Quên mật khẩu";
  static const forgotPasswordHint =
      "Nhập email đã dùng để tạo tài khoản. Mình sẽ gửi link đặt lại mật khẩu.";
  static const sendResetLink = "Gửi link đặt lại";
  static const sendResetLinkLoading = "Đang gửi…";
  static const resetLinkSentTitle = "Đã gửi link";
  static String resetLinkSentMessage(String email) =>
      "Nếu $email có tài khoản Tổ Ấm, link đặt lại mật khẩu sẽ tới trong vài phút.";
  static const backToSignInButton = "Về Đăng nhập";

  // Set new password
  static const setPasswordTitle = "Đặt mật khẩu mới";
  static String setPasswordFor(String email) => "Cho tài khoản $email";
  static const setPasswordButton = "Đặt mật khẩu";
  static const setPasswordLoading = "Đang lưu…";
  static const errorLinkExpired =
      "Link đã hết hạn. Hãy gửi lại link đặt lại mật khẩu.";
  static const errorSamePassword = "Mật khẩu mới phải khác mật khẩu cũ.";
  static const electricity = "Điện";
  static const water = "Nước";
  static const overview = "Tổng quan";
  static const transactions = "Sổ giao dịch";
  static const dues = "Cần trả";
  static const assets = "Tài sản";
  static const notifications = "Thông báo";
  static const personal = "Cá nhân";
  static const personalInfo = "Thông tin";
  static const personalShare = "Chia sẻ";
  static const personalSettings = "Cài đặt";
  static const personalSettingsDesc =
      "Nhà, lịch nhắc, giao diện, bảo mật · cài ra Màn hình chính";
  static const netWorth = "Tài sản ròng";
  static String netWorthHomeLabel(String homeName) =>
      "Tài sản ròng · $homeName";
  static String monthSpentLabel(int month) => "Đã chi tháng $month";
  static String monthIncomeLabel(int month) => "Thu nhập tháng $month";
  static const incomeSpendTrend = "Thu/Chi 6 tháng gần nhất";
  static const managedHome = "Nhà đang quản lý";
  static const quickAddPickTitle = "Thêm nhanh";
  static const tabUtilities = "Điện · Nước";
  static const tabDaily = "Hàng ngày";
  static const tabCreditDebt = "Tín dụng · Nợ";
  static const tabWallet = "Ví";
  static const tabSavings = "Tiết kiệm";
  static const loadFailedTitle = "Không tải được dữ liệu";
  static const loadFailedHint = "Kiểm tra mạng rồi thử lại.";
  static const filterOverdue = "Quá hạn";
  static const filterUpcoming = "Sắp đến hạn";
  static const filterDone = "Đã xử lý";
  static const noNotifications = "Không có thông báo";
  static const noNotificationsHint =
      "Đến ngày chụp hoá đơn, lãnh lương hay trả nợ, nhắc việc sẽ hiện ở đây.";
  static const noNotificationsMatch = "Không có nhắc việc phù hợp bộ lọc";
  static const noNotificationsMatchHint =
      "Thử chọn Tất cả để xem mọi nhắc việc.";
  static const notificationScheduleShortcut = "Cài lịch nhắc";
  static const reminderOverdue = "Quá hạn";
  static const reminderUpcoming = "Sắp đến";
  static const reminderDone = "Đã xử lý";
  static const income = "Thu nhập";
  static const addIncome = "Lưu lương tháng";
  static const noIncome = "Chưa nhập lương tháng này";
  static const incomeSource = "Nguồn";
  static const salary = "Lương";
  static const monthIncome = "Tổng thu";
  static const monthSpend = "Tổng chi";
  static const monthNet = "Chênh lệch";
  static const expenses = "Chi tiêu";
  static const addExpense = "Thêm chi tiêu";
  static const editExpense = "Sửa chi tiêu";
  static const deleteExpense = "Xóa chi tiêu";
  static const deleteExpenseConfirm = "Xóa khoản chi này? Không thể hoàn tác.";
  static const noExpenses = "Chưa có chi tiêu nào trong tháng này";
  static const noExpensesHint = "Bấm + ở thanh dưới để ghi khoản chi đầu tiên.";
  static const category = "Danh mục";
  static String totalSpendMonth(int month) => "Tổng chi tháng $month";
  static String incomeMonthLabel(int month) => "Thu nhập tháng $month";
  static const incomeNone = "Chưa có";
  static const whoSpent = "Ai đã chi";
  static const expenseItems = "Khoản chi";
  static String monthTitle(String mmYyyy) => "Tháng $mmYyyy";
  static const expenseCategoriesTitle = "Danh mục chi tiêu";
  static const expenseCategoriesHint = "Danh mục dùng chung cho cả nhà.";
  static const categoryDefault = "Mặc định";
  static const addCategory = "Thêm danh mục";
  static const editCategory = "Sửa danh mục";
  static const categoryName = "Tên danh mục";
  static const categoryIcon = "Biểu tượng";
  static const categoryColor = "Màu";
  static const deleteCategory = "Xoá danh mục";
  static const deleteCategoryTitle = "Xoá danh mục?";
  static const deleteCategoryConfirm = "Không hoàn tác được.";
  static const categoriesOwnerOnly = "Chỉ chủ nhà sửa được danh mục.";
  static const categoryNameTaken = "Đã có danh mục tên này.";
  static const categoryDeleteInUse =
      "Danh mục này đã có khoản chi nên không xoá được. Bạn có thể đổi tên.";
  static const paidBy = "Người trả";
  static const expenseDate = "Ngày chi";
  static const receiptPhoto = "Ảnh hoá đơn";
  static const spendByCategory = "Chi theo danh mục";
  static const invalidExpenseAmount = "Nhập số tiền chi hợp lệ.";
  static const quickAddExpense = "Thêm nhanh";
  static const quickAddMoreDetails = "Thêm chi tiết hơn";
  static const quickAddExpand = "Thêm ghi chú / ngày";
  static const expenseAddedUndo = "Đã thêm";
  static const undo = "Hoàn tác";
  static const toastSaved = "Đã lưu";
  static const toastExpenseAdded = "Đã thêm chi tiêu";
  static const toastExpenseSaved = "Đã lưu chi tiêu";
  static const toastExpenseDeleted = "Đã xóa chi tiêu";
  static const toastElectricityAdded = "Đã thêm kỳ điện";
  static const toastElectricitySaved = "Đã lưu kỳ điện";
  static const toastElectricityDeleted = "Đã xóa kỳ điện";
  static const toastWaterAdded = "Đã thêm kỳ nước";
  static const toastWaterSaved = "Đã lưu kỳ nước";
  static const toastWaterDeleted = "Đã xóa kỳ nước";
  static const toastMarkedPaid = "Đã đánh dấu đã thanh toán";
  static const toastMarkedUnpaid = "Đã đánh dấu chưa thanh toán";
  static const toastBankAccountAdded = "Đã thêm thẻ";
  static const toastBankAccountSaved = "Đã lưu thẻ";
  static const toastBankAccountDeleted = "Đã xóa thẻ";
  static const toastBankPeriodSaved = "Đã lưu kỳ thẻ";
  static const toastDebtAdded = "Đã thêm khoản nợ";
  static const toastDebtSaved = "Đã lưu khoản nợ";
  static const toastDebtPaymentAdded = "Đã ghi thanh toán";
  static const toastSavingsAdded = "Đã thêm tiết kiệm";
  static const toastSavingsSaved = "Đã lưu tiết kiệm";
  static const toastContributionAdded = "Đã nạp tiết kiệm";
  static const toastIncomeSaved = "Đã lưu thu nhập";
  static const toastHomeSaved = "Đã lưu thông tin nhà";
  static const toastHomeDeleted = "Đã xóa nhà";
  static const toastHomeCreated = "Đã tạo nhà";
  static const toastScheduleSaved = "Đã lưu lịch nhắc";
  static const toastInviteSent =
      "Đã lưu lời mời. Họ vào nhà khi đăng nhập Google đúng email này.";
  static const toastInviteCancelled = "Đã huỷ lời mời";
  static const toastPinSaved = "Đã lưu mã PIN";
  static const readingReceiptAmount = "Đang đọc số tiền...";
  static const receiptAmountHint = "Đã tự đọc, kiểm tra lại trước khi lưu";
  static const receiptAmountFailed =
      "Không đọc được số tiền, nhập tay giúp mình nhé";
  static const settings = "Cài đặt";
  static const signOut = "Đăng xuất";
  static const homes = "Nhà";
  static const addHome = "Thêm nhà";
  static const homeName = "Tên nhà";
  static const trackingMode = "Cách nhập điện / nước";
  static const modeMeter = "Nhập số công tơ — tự tính tiền";
  static const modeInvoice = "Nhập tiền trên hoá đơn";
  static const modeMeterHint =
      "Nhà có đồng hồ. Mỗi kỳ nhập số cũ và số mới; app nhân với đơn giá.";
  static const modeInvoiceHint =
      "Nhà nhận hoá đơn MoMo hoặc ngân hàng. Chỉ nhập số tiền và ảnh.";
  static const save = "Lưu";
  static const edit = "Sửa";
  static const delete = "Xóa";
  static const cancel = "Huỷ";
  static const kwhRate = "Đơn giá (đ/kWh)";
  static const m3Rate = "Đơn giá (đ/m³)";
  static const previousKwh = "Số cũ (kWh)";
  static const newKwh = "Số mới (kWh)";
  static const previousM3 = "Số cũ (m³)";
  static const newM3 = "Số mới (m³)";
  static const consumption = "Tiêu thụ";
  static const amount = "Số tiền (đ)";
  static const month = "Tháng";
  static const day = "Ngày";
  static const selectMonth = "Chọn tháng";
  static const selectDay = "Chọn ngày";
  static const previousMonth = "Tháng trước";
  static const nextMonth = "Tháng sau";
  static const previousDay = "Ngày trước";
  static const nextDay = "Ngày sau";
  static const spendTrend = "Tổng chi 6 tháng";
  static const ok = "OK";
  static const done = "Xong";
  static const note = "Ghi chú";
  static const photo = "Ảnh hoá đơn";
  static const pickPhoto = "Chọn ảnh hoá đơn";
  static const pickPhotoReplace = "Đổi ảnh khác";
  static const photoSelected = "Đã chọn ảnh";
  static const removePhoto = "Bỏ ảnh";
  static const photoConstraintHint = "Ảnh JPEG, tự nén còn tối đa 1600px.";
  static const addPeriod = "Thêm kỳ điện";
  static const editPeriod = "Sửa kỳ điện";
  static const deletePeriod = "Xóa kỳ điện";
  static const deletePeriodConfirm = "Xóa kỳ điện này? Không thể hoàn tác.";
  static const addWaterPeriod = "Thêm kỳ nước";
  static const editWaterPeriod = "Sửa kỳ nước";
  static const deleteWaterPeriod = "Xóa kỳ nước";
  static const deleteWaterPeriodConfirm =
      "Xóa kỳ nước này? Không thể hoàn tác.";
  static const duplicatePeriodTitle = "Kỳ điện đã tồn tại";
  static const duplicatePeriodConfirm =
      "Tháng này đã có kỳ điện. Ghi đè dữ liệu cũ?";
  static const duplicatePeriodHint =
      "Tháng này đã có kỳ điện — lưu sẽ ghi đè số cũ.";
  static const duplicateWaterPeriodTitle = "Kỳ nước đã tồn tại";
  static const duplicateWaterPeriodConfirm =
      "Tháng này đã có kỳ nước. Ghi đè dữ liệu cũ?";
  static const duplicateWaterPeriodHint =
      "Tháng này đã có kỳ nước — lưu sẽ ghi đè số cũ.";
  static const overwrite = "Ghi đè";
  static const noHomes = "Chưa có nhà. Tạo nhà hoặc nhận lời mời.";
  static const emptyHomeTitle = "Chưa có nhà";
  static const emptyHomeHint =
      "Tạo nhà mới, hoặc vào nhà người thân bằng lời mời.";
  static const signedInLabel = "Đang đăng nhập";
  static const receiveInvite = "Nhận lời mời";
  static const receiveInviteHint =
      "Nhập mã 6 ký tự. Chủ nhà xem mã ở Cá nhân → Thành viên. Dán cả liên kết mời cũng được.";
  static const enterHome = "Vào nhà";
  static const enteringHome = "Đang vào nhà…";
  static const joinedHome = "Đã vào nhà";
  static const inviteCodeInvalid =
      "Mã mời không đúng hoặc đã hết hạn. Nhờ chủ nhà tạo mã mới.";
  static const inviteCodeLocked = "Nhập sai nhiều lần. Thử lại sau 15 phút.";
  static const inviteCodeOtherError = "Không vào được nhà. Thử lại.";
  static const inviteCodeLabel = "Mã mời";
  static const inviteCodeCopy = "Sao chép mã";
  static const inviteCodeCopied = "Đã sao chép mã mời";
  static String inviteCodeExpiry(String date) =>
      "Hết hạn $date · dùng chung với mã QR";
  static const emptyHomeName = "Nhập tên nhà giúp mình nhé.";
  static const noPeriods = "Chưa có kỳ điện nào được ghi nhận";
  static const noPeriodsHint = "Bấm + ở thanh dưới để thêm kỳ điện đầu tiên.";
  static const noWaterPeriods = "Chưa có kỳ nước nào được ghi nhận";
  static const noWaterPeriodsHint =
      "Bấm + ở thanh dưới để thêm kỳ nước đầu tiên.";
  static const invite = "Mời thành viên";
  static const inviteScopeHint =
      "Đưa mã QR hoặc copy liên kết mời. App không gửi email.";
  static const inviteEmail = "Email Google";
  static const inviteInvalidEmail = "Nhập email Google hợp lệ.";
  static const inviteAlreadyMember =
      "Email này đã là thành viên của nhà — không cần mời lại.";
  static const inviteAlreadyPending = "Đã có lời mời đang chờ cho email này.";
  static const sendInvite = "Mời vào nhà";
  static const members = "Thành viên";
  static const removeMember = "Xoá khỏi nhà";
  static const removeMemberTitle = "Xoá thành viên?";
  static String removeMemberConfirmHint(String name) =>
      "$name sẽ không còn xem nhà này. Chi tiêu, thu nhập và hoá đơn họ đã ghi vẫn giữ.";
  static const toastMemberRemoved = "Đã xoá thành viên";
  static const removeMemberOwner =
      "Không xoá được chủ nhà. Họ tự rời hoặc chuyển quyền trước.";
  static const removeMemberSelf = "Muốn ra khỏi nhà, dùng Rời khỏi nhà này.";
  static const accountEmail = "Email";
  static const accountSignIn = "Đăng nhập";
  static const accountGoogle = "Google";
  static const managedHomeOthers = "Nhà khác";
  static const owner = "Chủ nhà";
  static const member = "Thành viên";
  static const pendingInvites = "Lời mời đang chờ";
  static const photoDueDay = "Ngày chụp hoá đơn";
  static const payday = "Ngày lãnh lương";
  static const remindDay = "Ngày nhắc";
  static const dayOfMonth = "Ngày trong tháng (1–31)";
  static const exportIcs = "Tải lịch nhắc (.ics)";
  // Also used as reminder titles in Thông báo, where the row carries its own
  // due date — so these stay date-neutral instead of saying "Hôm nay".
  static const bannerToday = "Hôm nay";
  static const bannerPhoto = "Chụp hoá đơn điện / nước";
  static const bannerPayday = "Lãnh lương";
  static const bannerRemind = "Ghi số & đóng tiền điện / nước";
  static const firstPeriodHint = "Kỳ đầu: nhập cả số cũ và số mới.";
  static const firstWaterPeriodHint = "Kỳ nước đầu: nhập cả số cũ và số mới.";
  static const invalidReadings = "Số mới phải lớn hơn hoặc bằng số cũ.";
  static const invalidAmount = "Nhập số tiền hợp lệ.";
  static const roleOwnerOnly = "Chỉ chủ nhà mới sửa cài đặt.";
  static const switchHome = "Chọn nhà";
  static const lastPeriod = "Kỳ gần nhất";
  static const avgSixMonths = "TB 6 tháng";
  static const trendSixMonths = "6 tháng gần đây";
  static const hasPhoto = "Có ảnh";
  static const viewPhoto = "Xem ảnh";
  static const noPhoto = "Chưa ảnh";
  static const retry = "Thử lại";
  static const settingsHome = "Nhà";
  static const currentHome = "Nhà hiện tại";
  static const changeHome = "Đổi nhà";
  static const createNewHome = "Tạo nhà mới";
  static const youAreOwner = "Bạn là chủ nhà";
  static const youAreMember = "Bạn là thành viên";
  static const noMembersYet = "Chưa có thành viên";
  static String memberCountRoleLine(int count, {required bool isOwner}) =>
      "$count thành viên · ${isOwner ? youAreOwner : youAreMember}";
  static String scheduleMeterDay(int day) => "Đồng hồ ngày $day";
  static String scheduleSalaryDay(int day) => "Lương ngày $day";
  static const scheduleNotSet = "Chưa đặt lịch";
  static String membersSectionCount(int count) => "Thành viên · $count";
  static const inviteFamily = "Mời người thân";
  static const homesAndMembers = "Nhà & thành viên";
  static const deleteHome = "Xóa nhà";
  static const deleteHomeConfirm =
      "Xóa nhà này và toàn bộ dữ liệu (điện, nước, chi tiêu, …)? Không thể hoàn tác.";
  static const deleteHomeHint = "Chỉ chủ nhà mới được xóa.";
  static const deletingHome = "Đang xóa…";
  static const leaveHome = "Rời khỏi nhà này";
  static const leaveHomeConfirmTitle = "Rời khỏi nhà?";
  static const leaveHomeConfirmHint =
      "Chi tiêu, thu nhập và hoá đơn điện / nước bạn đã ghi vẫn thuộc nhà này. Bạn sẽ không còn xem hay sửa được.";
  static const leaveHomeConfirm = "Rời nhà";
  static const leavingHome = "Đang rời…";
  static const toastLeftHome = "Đã rời nhà";
  static const leaveHomeNewOwner = "Người nhận quyền chủ nhà";
  static const leaveHomeNewOwnerHint =
      "Chọn thành viên sẽ thành chủ nhà trước khi bạn rời.";
  static const leaveHomePickOwner = "Chọn thành viên";
  static const leaveHomeSoleOwnerHint =
      "Bạn là chủ nhà duy nhất. Xóa nhà trong Cài đặt → Nhà, hoặc mời thành viên bằng mã QR rồi chuyển quyền.";
  static const settingsSchedule = "Lịch nhắc";
  static const settingsMembers = "Thành viên";
  static const settingsAccount = "Tài khoản";
  static const linkedGoogleAccount = "Đang liên kết tài khoản Google";
  static const accountEmailManagedHint =
      "Tên và email lấy từ Google. Muốn đổi thì đổi trong tài khoản Google.";
  static const accountRole = "Vai trò";
  static const settingsAppearance = "Giao diện";
  static const settingsSecurity = "Bảo mật";
  static const settingsInstall = "Thêm ra Màn hình chính";
  static const settingsNotifyTitle = "Bật thông báo";
  static const settingsNotifyDesc = "Nhắc lịch nhà và khi có bản cập nhật app";
  static const settingsNotifyIosHint =
      "iPhone: thêm Tổ Ấm ra Màn hình chính rồi bật thông báo trong app.";
  static const settingsNotifyNotConfigured =
      "Chưa cấu hình Firebase trên bản build này.";
  static const settingsNotifyDenied =
      "Bạn đã từ chối quyền thông báo. Bật lại trong cài đặt trình duyệt / hệ thống.";
  static const settingsNotifyTokenFailed =
      "Không lấy được quyền gửi thông báo. Thử lại sau.";
  static const settingsNotifySaveFailed =
      "Đã được quyền nhưng chưa lưu được thiết bị. Thử lại.";
  static const settingsNotifyOn = "Đã bật thông báo.";
  static const settingsNotifyOff = "Đã tắt thông báo.";
  static const settingsHomeDesc = "Tên nhà, đơn giá điện / nước";
  static const settingsScheduleDesc = "Ngày chụp, lương, nhắc · xuất .ics";
  static const settingsMembersDesc = "QR mời vào nhà · thành viên";
  static const settingsAccountDesc = "Đăng xuất";
  static const settingsAppearanceDesc = "Sáng / tối, màu nhấn, hiệu ứng kính";
  static const settingsSecurityDesc = "Khoá ứng dụng bằng PIN";
  static const settingsInstallDesc = "iPhone: cài nhanh ra Màn hình chính";
  static const installBannerTitle = "Thêm Tổ Ấm ra Màn hình chính";
  static const installBannerIosSafari =
      "Bấm Cài nhanh → Cài đặt → Cài. iOS có thể báo Chưa xác minh — bấm Cài tiếp.";
  static const installBannerIosInApp =
      "Zalo không cài được. Bấm ⋯ → Mở bằng Safari, rồi bấm Cài nhanh trên iPhone.";
  static const installBannerAndroid =
      "Chrome → menu ⋮ → Cài đặt ứng dụng (hoặc Thêm vào màn hình chính).";
  static const installBannerAndroidInApp =
      "Mở bằng Chrome, đừng mở trong Zalo. Rồi menu ⋮ → Thêm vào màn hình chính.";
  static const installIosWebClip = "Cài nhanh trên iPhone";
  static const installIosWebClipSteps =
      "Bấm Cài nhanh → Cho phép → Cài đặt → Cài. iOS có thể báo \"Chưa xác minh\" — bấm Cài tiếp.";
  static const installIosWebClipInApp =
      "Mở bằng Safari trước, rồi bấm Cài nhanh trên iPhone.";
  static const installGuide = "Mã QR cài app";
  static const installDismiss = "Đóng";
  static const installQrSectionTitle = "Cài đặt trên điện thoại khác";
  static const installQrHint =
      "Quét mã để mở trang cài Tổ Ấm ra Màn hình chính. Mã này không thêm người vào nhà — dùng Chia sẻ để mời thành viên.";
  static const installCopyLink = "Sao chép liên kết (cho bạn)";
  static const installLinkCopied = "Đã sao chép liên kết";
  static const installIosProfileRemoveTitle = "Gỡ profile khỏi iPhone";
  static const installIosProfileRemoveSteps =
      "Cài đặt → Cài đặt chung → VPN và Quản lý thiết bị → Cài Tổ Ấm lên iPhone → Gỡ cấu hình.";
  static const installIosProfileRemoveNote =
      "Gỡ profile sẽ xóa icon Tổ Ấm trên Màn hình chính. Cài lại bằng Cài nhanh trên iPhone ở trên.";
  static const themeModeLabel = "Chế độ";
  static const themeModeSystem = "Hệ thống";
  static const themeModeLight = "Sáng";
  static const themeModeDark = "Tối";
  static const themeAccent = "Màu nhấn";
  static const themeGlass = "Hiệu ứng kính";
  static const themeGlassDesc =
      "Nền trong suốt mờ như kính. Có thể chậm hơn trên trình duyệt.";
  static const history = "Lịch sử";
  static const filterHistory = "Lọc lịch sử";
  static const filterAll = "Tất cả";
  static const filterYear = "Năm";
  static const filterMonth = "Tháng";
  static const sortNewest = "Mới nhất";
  static const sortOldest = "Cũ nhất";
  static const sortLabel = "Sắp xếp";
  static const recordedAt = "Ngày ghi";
  static const selectRecordedAt = "Chọn ngày giờ ghi";
  static const hasNote = "Có ghi chú";
  static const noHistoryMatch = "Không có kỳ điện phù hợp bộ lọc";
  static const noWaterHistoryMatch = "Không có kỳ nước phù hợp bộ lọc";
  static const noHistoryMatchHint = "Mở bộ lọc và chọn Tất cả để xem lại.";
  static const detailPeriod = "Chi tiết kỳ điện";
  static const detailWaterPeriod = "Chi tiết kỳ nước";
  static const cancelInvite = "Huỷ lời mời";
  static const cancelInviteConfirm = "Huỷ lời mời đã gửi đến";
  static const pendingInviteHint = "Đang chờ chấp nhận";
  static const sending = "Đang gửi…";
  static const joinQrTitle = "Mời vào nhà";
  static const joinQrHint =
      "Người nhà quét mã QR hoặc nhập mã mời, đăng nhập Google — sẽ thấy nhà này.";
  static const joinQrLoading = "Đang tạo mã mời…";
  static const joinQrExpiryHint = "Mã có hạn 14 ngày. Tạo mã mới nếu cần.";
  static const joinQrCopy = "Sao chép liên kết mời";
  static const joinQrCopied = "Đã sao chép liên kết mời";
  static const joinQrCreate = "Tạo mã QR";
  static const joinQrRegenerate = "Tạo mã mới";
  static const joinQrRevoke = "Thu hồi mã";
  static const joinQrRotated = "Đã tạo mã mới";
  static const joinQrRevoked = "Đã thu hồi mã mời";
  static const paymentStatus = "Trạng thái";
  static const paid = "Đã thanh toán";
  static const unpaid = "Chưa thanh toán";
  static const noStatement = "Chưa có sao kê";
  static const markPaid = "Đánh dấu đã thanh toán";
  static const markUnpaid = "Bỏ đánh dấu";
  static const appVersion = "Phiên bản";

  // Lock / PIN
  static const lockTitle = "Nhập PIN";
  static const lockWrongPin = "PIN không đúng";
  static const setupPinTitle = "Tạo mã PIN";
  static const setupPinConfirmTitle = "Xác nhận PIN";
  static const setupPinMismatch = "Hai lần nhập không khớp";
  static const setupPinTooShort = "PIN cần đủ 6 số";
  static const changePin = "Đổi PIN";
  static const enableAppLock = "Khoá ứng dụng";
  static const appLockNotEnabled = "Chưa bật khoá ứng dụng";
  static const autoLockLabel = "Tự khoá khi tạm ẩn app";
  static const autoLockImmediate = "Ngay lập tức";
  static const autoLockOneMinute = "Sau 1 phút";
  static const autoLockFiveMinutes = "Sau 5 phút";
  static const disableAppLock = "Tắt khoá ứng dụng";

  // Finance hub
  static const finance = "Tài chính";
  static const wallet = "Ví";
  static const walletDesc = "Tiền mặt, tài khoản, tín dụng và nợ";
  static const walletCash = "Tiền mặt";
  static const walletBank = "Tài khoản NH";
  static const walletEwallet = "Ví điện tử";
  static const walletBalance = "Số dư";
  static const walletTotal = "Tổng số dư ví";
  static const addWallet = "Thêm ví";
  static const editWallet = "Sửa ví";
  static const deleteWallet = "Xóa ví";
  static const deleteWalletConfirm = "Xóa ví và toàn bộ lịch sử giao dịch?";
  static const walletAdjust = "Điều chỉnh số dư";
  static const walletTransfer = "Chuyển giữa ví";
  static const walletTransferFrom = "Từ ví";
  static const walletTransferTo = "Sang ví";
  static const walletHistory = "Lịch sử";
  static const walletPayFrom = "Ví";
  static const walletPayFromNone = "Không trừ ví";
  static const walletPickTitle = "Chọn ví";
  static String walletBalanceOf(String amount) => "Số dư $amount";
  static const walletPayFromNoneHint = "Chỉ ghi chi tiêu, không đổi số dư ví";
  static const walletOverBalance = "Số tiền lớn hơn số dư ví.";
  static const walletInitialBalance = "Số dư ban đầu";
  static const noWallets = "Chưa có ví nào";
  static const noWalletTxns = "Chưa có giao dịch";
  static const toastWalletAdded = "Đã thêm ví";
  static const toastWalletSaved = "Đã lưu ví";
  static const toastWalletDeleted = "Đã xóa ví";
  static const toastWalletAdjusted = "Đã điều chỉnh số dư";
  static const toastWalletTransferred = "Đã chuyển tiền";
  static const walletTxnAdjust = "Điều chỉnh";
  static const walletTxnExpense = "Chi tiêu";
  static const walletTxnTransferOut = "Chuyển đi";
  static const walletTxnTransferIn = "Nhận chuyển";
  static const walletSectionCredit = "Tín dụng ngân hàng";
  static const walletSectionDebts = "Nợ vay mượn";
  static const walletSeeAll = "Xem tất cả";
  static const bankCredit = "Tín dụng NH";
  static const personalDebts = "Nợ vay mượn";
  static const savings = "Tiết kiệm";
  static const bankCreditDesc = "Thẻ tín dụng, hạn mức, sao kê";
  static const personalDebtsDesc = "Mình nợ / người khác nợ mình";
  static const savingsDesc = "Gửi kỳ hạn và mục tiêu tiết kiệm";
  static const addBankAccount = "Thêm thẻ / hạn mức";
  static const editBankAccount = "Sửa thẻ / hạn mức";
  static const bankName = "Ngân hàng";
  static const bankPickHint = "Chọn ngân hàng";
  static const bankOther = "Khác / tự nhập";
  static const creditLimit = "Hạn mức (đ)";
  static const statementDay = "Ngày chốt sao kê";
  static const dueDay = "Ngày đến hạn";
  static const balanceUsed = "Đã sử dụng (đ)";
  static const paymentDue = "Số phải trả (đ)";
  static const paymentMade = "Đã trả (đ)";
  static const remainingCredit = "Còn lại";
  static const addBankPeriod = "Thêm kỳ sao kê";
  static const editBankPeriod = "Sửa kỳ sao kê";
  static const noBankAccounts = "Chưa có thẻ tín dụng nào";
  static const deleteBankAccount = "Xóa thẻ";
  static const deleteBankAccountConfirm =
      "Xóa thẻ và mọi kỳ sao kê? Không thể hoàn tác.";
  static const invalidDay = "Ngày phải từ 1 đến 31";

  // Personal debts
  static const iOwe = "Mình nợ";
  static const owedToMe = "Nợ mình";
  static const addDebt = "Thêm khoản nợ";
  static const editDebt = "Sửa khoản nợ";
  static const counterparty = "Người liên quan";
  static const principalAmount = "Số gốc (đ)";
  static const remainingAmount = "Còn lại (đ)";
  static const dueDate = "Hạn trả";
  static const interestRate = "Lãi suất (%/năm)";
  static const settled = "Đã tất toán";
  static const openDebt = "Đang mở";
  static const addPayment = "Ghi nhận trả";
  static const paymentHistory = "Lịch sử trả";
  static const noDebts = "Chưa có khoản nợ nào";
  static const debtDirection = "Chiều nợ";
  static const deleteDebt = "Xóa khoản nợ";
  static const deleteDebtConfirm = "Xóa khoản nợ này? Không thể hoàn tác.";

  // Savings
  static const termDeposit = "Sổ tiết kiệm ngân hàng";
  static const savingsGoal = "Tiết kiệm mục tiêu";
  // Short forms for the segmented control, where the full names wrap to two
  // lines and leave the two segments different heights.
  static const termDepositShort = "Sổ ngân hàng";
  static const savingsGoalShort = "Mục tiêu";
  static const addSavings = "Thêm tiết kiệm";
  static const editSavings = "Sửa tiết kiệm";
  static const savingsType = "Loại";
  static const savingsName = "Tên";
  static const termMonths = "Kỳ hạn (tháng)";
  static const maturityDate = "Ngày đáo hạn";
  static const targetAmount = "Mục tiêu (đ)";
  static const currentAmount = "Số dư hiện tại (đ)";
  static const addContribution = "Nạp thêm";
  static const noSavings = "Chưa có khoản tiết kiệm nào";
  static const daysToMaturity = "Còn {days} ngày đến đáo hạn";
  static const matured = "Đã đến hạn";
  static const deleteSavings = "Xóa tiết kiệm";
  static const deleteSavingsConfirm =
      "Xóa khoản tiết kiệm này? Không thể hoàn tác.";

  // MVP remaining screens
  static String overviewHomeMonth(String homeName, int month, int year) =>
      "$homeName · Tháng $month/$year";
  static const thisMonth = "Tháng này";
  static const spendShort = "Chi";
  static const incomeShort = "Thu";
  static const quickOpen = "Mở nhanh";
  static const notEntered = "Chưa nhập";
  static String previousMonthAmount(int month, String amount) =>
      "Tháng $month: $amount";
  static String itemCount(int count) => "$count khoản";
  static String recordMeterMonth(int month) => "Ghi chỉ số tháng $month";
  static String incomeQuickSubtitle(int count, String amount) =>
      "$count khoản · $amount";
  static const bannerPhotoTitle = "Hôm nay chụp đồng hồ";
  static String bannerPhotoBody(int month) => "Ghi số điện, nước tháng $month";
  static const bannerPhotoAction = "Chụp";
  static const bannerPaydayTitle = "Hôm nay ngày lương";
  static const bannerPaydayBody = "Ghi khoản thu nhập khi lương về.";
  static const bannerPaydayAction = "Ghi";
  static const bannerRemindTitle = "Hôm nay ngày nhắc";
  static const bannerRemindBody = "Cả nhà xem lại chi tiêu trong tháng.";
  static const unsaved = "Chưa lưu";
  static const saved = "Đã lưu";
  static const byMeter = "Theo chỉ số";
  static const enterAmount = "Nhập số tiền";
  static const oldKwh = "Chỉ số cũ (kWh)";
  static const newKwhLabel = "Chỉ số mới (kWh)";
  static const oldM3 = "Chỉ số cũ (m³)";
  static const newM3Label = "Chỉ số mới (m³)";
  static String consumptionKwh(String used) => "Tiêu thụ $used kWh";
  static String consumptionM3(String used) => "Tiêu thụ $used m³";
  static String tempRateKwh(String rate) => "Tạm tính $rate/kWh";
  static String tempRateM3(String rate) => "Tạm tính $rate/m³";
  static const meterPhoto = "Ảnh đồng hồ";
  static const invoicePhoto = "Ảnh hoá đơn";
  static const photoOptional = "Không bắt buộc";
  static const retakePhoto = "Chụp lại";
  static const addPhoto = "Thêm ảnh";
  static String capturedAt(String stamp) => "Đã chụp $stamp";
  static const saveElectricityBill = "Lưu tiền điện";
  static const saveWaterBill = "Lưu tiền nước";
  static const invoiceAmountHint =
      "Chỉ cần nhập số tiền trên hoá đơn, không cần chỉ số.";
  static const waterAmount = "Số tiền nước";
  static const whoPaid = "Ai chi";
  static const saveChanges = "Lưu thay đổi";
  static const deleteThisExpense = "Xoá khoản chi này";
  static const amountLabel = "Số tiền";
  static const noteLabel = "Ghi chú";
  static const dayLabel = "Ngày";
  static const todayLabel = "Hôm nay";
  static const noExpenseYet = "Chưa có khoản chi nào";
  static String noExpenseMonthHint(int month, int year) =>
      "Tháng $month/$year chưa ghi khoản chi nào.\nBấm \"Thêm chi tiêu\" để ghi khoản đầu tiên.";
  static const addIncomeCta = "Thêm thu nhập";
  static const editIncome = "Sửa thu nhập";
  static const deleteThisIncome = "Xoá khoản thu này";
  static const noIncomeYet = "Chưa có khoản thu nào";
  static String noIncomeMonthHint(int month, int year) =>
      "Tháng $month/$year chưa ghi khoản thu nào.\nBấm \"Thêm thu nhập\" để ghi khoản đầu tiên.";
  static String totalIncomeMonth(int month) => "Tổng thu tháng $month";
  static const whoReceived = "Ai nhận";
  static const incomeTitle = "Nội dung";
  static const scheduleSubtitle = "Nhắc cả nhà ghi chép đúng hạn";
  static const schedulePhotoTitle = "Ngày chụp đồng hồ";
  static const schedulePhotoHint =
      "Nhắc chụp đồng hồ điện, nước để ghi chỉ số.";
  static const schedulePaydayTitle = "Ngày lương";
  static const schedulePaydayHint = "Nhắc ghi khoản thu nhập khi lương về.";
  static const scheduleRemindTitle = "Ngày nhắc";
  static const scheduleRemindHint = "Nhắc cả nhà xem lại chi tiêu trong tháng.";
  static String dayOfMonthLabel(int day) => "Ngày $day hàng tháng";
  static const scheduleFooter =
      "Lời nhắc hiện trên màn Tổng quan khi đến ngày.";
  static const pickDayOfMonth = "Chọn ngày trong tháng";
}
