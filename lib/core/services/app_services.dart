import "package:home_manager/core/services/bank_account_service.dart";
import "package:home_manager/core/services/electricity_service.dart";
import "package:home_manager/core/services/expense_service.dart";
import "package:home_manager/core/services/fcm_token_service.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/income_service.dart";
import "package:home_manager/core/services/invite_service.dart";
import "package:home_manager/core/services/notification_service.dart";
import "package:home_manager/core/services/personal_debt_service.dart";
import "package:home_manager/core/services/savings_service.dart";
import "package:home_manager/core/services/wallet_service.dart";
import "package:home_manager/core/services/water_service.dart";
import "package:supabase_flutter/supabase_flutter.dart";

/// App-wide service locator created once in [main], never in widget [build].
class AppServices {
  AppServices(
    SupabaseClient client, {
    HomeService? homes,
    ElectricityService? electricity,
    WaterService? water,
    ExpenseService? expenses,
    IncomeService? incomes,
    BillPhotoService? photos,
    InviteService? invites,
  }) : homes = homes ?? HomeService(client),
       electricity = electricity ?? ElectricityService(client),
       water = water ?? WaterService(client),
       expenses = expenses ?? ExpenseService(client),
       incomes = incomes ?? IncomeService(client),
       photos = photos ?? BillPhotoService(client),
       invites = invites ?? InviteService(client),
       bankAccounts = BankAccountService(client),
       personalDebts = PersonalDebtService(client),
       savings = SavingsService(client),
       wallets = WalletService(client),
       fcmTokens = FcmTokenService(client),
       notifications = NotificationService(tokens: FcmTokenService(client));

  final HomeService homes;
  final ElectricityService electricity;
  final WaterService water;
  final ExpenseService expenses;
  final IncomeService incomes;
  final BillPhotoService photos;
  final InviteService invites;
  final BankAccountService bankAccounts;
  final PersonalDebtService personalDebts;
  final SavingsService savings;
  final WalletService wallets;
  final FcmTokenService fcmTokens;
  final NotificationService notifications;
}
