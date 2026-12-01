import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sw.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('sw'),
  ];

  /// No description provided for @msg_Application.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get msg_Application;

  /// No description provided for @msg_Savings_transactions.
  ///
  /// In en, this message translates to:
  /// **'Savings transactions'**
  String get msg_Savings_transactions;

  /// No description provided for @msg_Quick_actions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get msg_Quick_actions;

  /// No description provided for @msg_Phone_number.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get msg_Phone_number;

  /// No description provided for @msg_Interest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get msg_Interest;

  /// No description provided for @msg_Your_session_has_expired_Please_sign_in_again.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get msg_Your_session_has_expired_Please_sign_in_again;

  /// No description provided for @msg_No_repayment_installments_are_available_for_this_loan.
  ///
  /// In en, this message translates to:
  /// **'No repayment installments are available for this loan.'**
  String get msg_No_repayment_installments_are_available_for_this_loan;

  /// No description provided for @msg_The_request_timed_out_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get msg_The_request_timed_out_Please_try_again;

  /// No description provided for @msg_Unable_to_connect_Check_your_internet_connection.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your internet connection.'**
  String get msg_Unable_to_connect_Check_your_internet_connection;

  /// No description provided for @msg_View_receipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get msg_View_receipt;

  /// No description provided for @msg_Control_number_requested.
  ///
  /// In en, this message translates to:
  /// **'Control number requested'**
  String get msg_Control_number_requested;

  /// No description provided for @msg_Reference.
  ///
  /// In en, this message translates to:
  /// **'Reference:'**
  String get msg_Reference;

  /// No description provided for @msg_Enter_a_valid_email_address.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get msg_Enter_a_valid_email_address;

  /// No description provided for @msg_How_to_pay.
  ///
  /// In en, this message translates to:
  /// **'How to pay'**
  String get msg_How_to_pay;

  /// No description provided for @msg_Date_of_birth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get msg_Date_of_birth;

  /// No description provided for @msg_Include_at_least_one_number.
  ///
  /// In en, this message translates to:
  /// **'Include at least one number.'**
  String get msg_Include_at_least_one_number;

  /// No description provided for @msg_Checking_your_institution_s_records.
  ///
  /// In en, this message translates to:
  /// **'Checking your institution\'s records. '**
  String get msg_Checking_your_institution_s_records;

  /// No description provided for @msg_Choose_a_file_no_larger_than_5_MB.
  ///
  /// In en, this message translates to:
  /// **'Choose a file no larger than 5 MB.'**
  String get msg_Choose_a_file_no_larger_than_5_MB;

  /// No description provided for @msg_Choose_a_KYC_document.
  ///
  /// In en, this message translates to:
  /// **'Choose a KYC document'**
  String get msg_Choose_a_KYC_document;

  /// No description provided for @msg_Payment_date.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get msg_Payment_date;

  /// No description provided for @msg_Not_specified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get msg_Not_specified;

  /// No description provided for @msg_Refresh_to_retry_loading_your_loans_and_savings_data.
  ///
  /// In en, this message translates to:
  /// **'Refresh to retry loading your loans and savings data.'**
  String get msg_Refresh_to_retry_loading_your_loans_and_savings_data;

  /// No description provided for @msg_Password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get msg_Password;

  /// No description provided for @msg_Enter_the_six_digit_code.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code.'**
  String get msg_Enter_the_six_digit_code;

  /// No description provided for @msg_Savings_balance.
  ///
  /// In en, this message translates to:
  /// **'Savings balance'**
  String get msg_Savings_balance;

  /// No description provided for @msg_Savings_accounts_linked_to_you_will_appear_here.
  ///
  /// In en, this message translates to:
  /// **'Savings accounts linked to you will appear here.'**
  String get msg_Savings_accounts_linked_to_you_will_appear_here;

  /// No description provided for @msg_Documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get msg_Documents;

  /// No description provided for @msg_Loading_your_profile.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile...'**
  String get msg_Loading_your_profile;

  /// No description provided for @msg_Not_provided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get msg_Not_provided;

  /// No description provided for @msg_Term.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get msg_Term;

  /// No description provided for @msg_This_is_the_balance_returned_by_your_institution_not_a_separate.
  ///
  /// In en, this message translates to:
  /// **'This is the balance returned by your institution, not a separate '**
  String
  get msg_This_is_the_balance_returned_by_your_institution_not_a_separate;

  /// No description provided for @msg_Reset_password.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get msg_Reset_password;

  /// No description provided for @msg_No_schedule_available.
  ///
  /// In en, this message translates to:
  /// **'No schedule available'**
  String get msg_No_schedule_available;

  /// No description provided for @msg_Refresh_to_try_again.
  ///
  /// In en, this message translates to:
  /// **'Refresh to try again.'**
  String get msg_Refresh_to_try_again;

  /// No description provided for @msg_Enter_a_valid_amount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get msg_Enter_a_valid_amount;

  /// No description provided for @msg_NEW_PASSWORD.
  ///
  /// In en, this message translates to:
  /// **'NEW PASSWORD'**
  String get msg_NEW_PASSWORD;

  /// No description provided for @msg_My_profile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get msg_My_profile;

  /// No description provided for @msg_Uploads_here_are_saved_to_your_KYC_documents_and_are_not_linked_to_this_loan_application.
  ///
  /// In en, this message translates to:
  /// **'Uploads here are saved to your KYC documents and are not linked to this loan application.'**
  String
  get msg_Uploads_here_are_saved_to_your_KYC_documents_and_are_not_linked_to_this_loan_application;

  /// No description provided for @msg_Back_to_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get msg_Back_to_sign_in;

  /// No description provided for @msg_Full_name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get msg_Full_name;

  /// No description provided for @msg_First_repayment.
  ///
  /// In en, this message translates to:
  /// **'First repayment'**
  String get msg_First_repayment;

  /// No description provided for @msg_The_passwords_do_not_match.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get msg_The_passwords_do_not_match;

  /// No description provided for @msg_Confirm_password.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get msg_Confirm_password;

  /// No description provided for @msg_Due_date.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get msg_Due_date;

  /// No description provided for @msg_A_clear_view_of_the_accounts_and_activity_you_manage_here.
  ///
  /// In en, this message translates to:
  /// **'A clear view of the accounts and activity you manage here.'**
  String get msg_A_clear_view_of_the_accounts_and_activity_you_manage_here;

  /// No description provided for @msg_Loading_login_history.
  ///
  /// In en, this message translates to:
  /// **'Loading login history...'**
  String get msg_Loading_login_history;

  /// No description provided for @msg_Opening_secure_document.
  ///
  /// In en, this message translates to:
  /// **'Opening secure document...'**
  String get msg_Opening_secure_document;

  /// No description provided for @msg_Disbursement_date.
  ///
  /// In en, this message translates to:
  /// **'Disbursement date'**
  String get msg_Disbursement_date;

  /// No description provided for @msg_No_repayments_yet.
  ///
  /// In en, this message translates to:
  /// **'No repayments yet'**
  String get msg_No_repayments_yet;

  /// No description provided for @msg_Upload_an_official_identity_education_or_government_document.
  ///
  /// In en, this message translates to:
  /// **'Upload an official identity, education or government document.'**
  String get msg_Upload_an_official_identity_education_or_government_document;

  /// No description provided for @msg_Dashboard_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Dashboard unavailable'**
  String get msg_Dashboard_unavailable;

  /// No description provided for @msg_SECURE_YOUR_ACCOUNT.
  ///
  /// In en, this message translates to:
  /// **'SECURE YOUR ACCOUNT'**
  String get msg_SECURE_YOUR_ACCOUNT;

  /// No description provided for @msg_The_service_is_temporarily_unavailable_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again.'**
  String get msg_The_service_is_temporarily_unavailable_Please_try_again;

  /// No description provided for @msg_Not_confirmed_within_60_seconds_The_payment_may_still.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed within 60 seconds. The payment may still '**
  String get msg_Not_confirmed_within_60_seconds_The_payment_may_still;

  /// No description provided for @msg_My_loans.
  ///
  /// In en, this message translates to:
  /// **'My loans'**
  String get msg_My_loans;

  /// No description provided for @msg_Purpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get msg_Purpose;

  /// No description provided for @msg_Repayment_history_and_receipts.
  ///
  /// In en, this message translates to:
  /// **'Repayment history and receipts'**
  String get msg_Repayment_history_and_receipts;

  /// No description provided for @msg_Payment_receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get msg_Payment_receipt;

  /// No description provided for @msg_Enter_your_customer_number_We_will_send_a_one_time_code_to_the_phone_number_already_on_your_account.
  ///
  /// In en, this message translates to:
  /// **'Enter your customer number. We will send a one-time code to the phone number already on your account.'**
  String
  get msg_Enter_your_customer_number_We_will_send_a_one_time_code_to_the_phone_number_already_on_your_account;

  /// No description provided for @msg_Use_a_different_customer_number.
  ///
  /// In en, this message translates to:
  /// **'Use a different customer number'**
  String get msg_Use_a_different_customer_number;

  /// No description provided for @msg_Choose_a_JPG_PNG_or_WebP_image.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG, PNG, or WebP image.'**
  String get msg_Choose_a_JPG_PNG_or_WebP_image;

  /// No description provided for @msg_Loan_applications.
  ///
  /// In en, this message translates to:
  /// **'Loan applications'**
  String get msg_Loan_applications;

  /// No description provided for @msg_Posted_repayments_across_your_loans_will_appear_here.
  ///
  /// In en, this message translates to:
  /// **'Posted repayments across your loans will appear here.'**
  String get msg_Posted_repayments_across_your_loans_will_appear_here;

  /// No description provided for @msg_Date_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Date unavailable'**
  String get msg_Date_unavailable;

  /// No description provided for @msg_Upload_KYC_document.
  ///
  /// In en, this message translates to:
  /// **'Upload KYC document'**
  String get msg_Upload_KYC_document;

  /// No description provided for @msg_Unable_to_load_notifications_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load notifications. Please try again.'**
  String get msg_Unable_to_load_notifications_Please_try_again;

  /// No description provided for @msg_Accepted_PDF_JPG_PNG_DOC_or_DOCX_Maximum_size_5_MB.
  ///
  /// In en, this message translates to:
  /// **'Accepted: PDF, JPG, PNG, DOC, or DOCX. Maximum size: 5 MB.'**
  String get msg_Accepted_PDF_JPG_PNG_DOC_or_DOCX_Maximum_size_5_MB;

  /// No description provided for @msg_New_password.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get msg_New_password;

  /// No description provided for @msg_Monthly_expenses.
  ///
  /// In en, this message translates to:
  /// **'Monthly expenses'**
  String get msg_Monthly_expenses;

  /// No description provided for @msg_Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get msg_Edit;

  /// No description provided for @msg_Personal_details.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get msg_Personal_details;

  /// No description provided for @msg_text.
  ///
  /// In en, this message translates to:
  /// **'•  '**
  String get msg_text;

  /// No description provided for @msg_No_savings_accounts.
  ///
  /// In en, this message translates to:
  /// **'No savings accounts'**
  String get msg_No_savings_accounts;

  /// No description provided for @msg_No_applications_yet.
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get msg_No_applications_yet;

  /// No description provided for @msg_Purpose_optional.
  ///
  /// In en, this message translates to:
  /// **'Purpose (optional)'**
  String get msg_Purpose_optional;

  /// No description provided for @msg_Loans_linked_to_your_customer_account_will_appear_here.
  ///
  /// In en, this message translates to:
  /// **'Loans linked to your customer account will appear here.'**
  String get msg_Loans_linked_to_your_customer_account_will_appear_here;

  /// No description provided for @msg_Loan_repayments.
  ///
  /// In en, this message translates to:
  /// **'Loan repayments'**
  String get msg_Loan_repayments;

  /// No description provided for @msg_Notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get msg_Notifications;

  /// No description provided for @msg_Loading_your_documents.
  ///
  /// In en, this message translates to:
  /// **'Loading your documents...'**
  String get msg_Loading_your_documents;

  /// No description provided for @msg_Applications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get msg_Applications;

  /// No description provided for @msg_Use_at_least_8_characters_with_uppercase_and_lowercase_letters_and_a_number.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with uppercase and lowercase letters and a number.'**
  String
  get msg_Use_at_least_8_characters_with_uppercase_and_lowercase_letters_and_a_number;

  /// No description provided for @msg_Institution_account.
  ///
  /// In en, this message translates to:
  /// **'Institution account'**
  String get msg_Institution_account;

  /// No description provided for @msg_4_Review.
  ///
  /// In en, this message translates to:
  /// **'4. Review'**
  String get msg_4_Review;

  /// No description provided for @msg_Female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get msg_Female;

  /// No description provided for @msg_Make_a_payment.
  ///
  /// In en, this message translates to:
  /// **'Make a payment'**
  String get msg_Make_a_payment;

  /// No description provided for @msg_Your_financial_snapshot.
  ///
  /// In en, this message translates to:
  /// **'Your financial snapshot'**
  String get msg_Your_financial_snapshot;

  /// No description provided for @msg_There_are_no_active_loan_products_available_right_now_Please_check_again_later.
  ///
  /// In en, this message translates to:
  /// **'There are no active loan products available right now. Please check again later.'**
  String
  get msg_There_are_no_active_loan_products_available_right_now_Please_check_again_later;

  /// No description provided for @msg_No_products_available.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get msg_No_products_available;

  /// No description provided for @msg_New_account_activity_will_appear_here.
  ///
  /// In en, this message translates to:
  /// **'New account activity will appear here.'**
  String get msg_New_account_activity_will_appear_here;

  /// No description provided for @msg_Outstanding_balance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding balance'**
  String get msg_Outstanding_balance;

  /// No description provided for @msg_Other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get msg_Other;

  /// No description provided for @msg_Your_applications.
  ///
  /// In en, this message translates to:
  /// **'Your applications'**
  String get msg_Your_applications;

  /// No description provided for @msg_Loading_loan_product.
  ///
  /// In en, this message translates to:
  /// **'Loading loan product...'**
  String get msg_Loading_loan_product;

  /// No description provided for @msg_Outstanding_loan_balance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding loan balance'**
  String get msg_Outstanding_loan_balance;

  /// No description provided for @msg_Occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get msg_Occupation;

  /// No description provided for @msg_Branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get msg_Branch;

  /// No description provided for @msg_Offline_snapshot_saved_records_may_be_up_to_24_hours_old.
  ///
  /// In en, this message translates to:
  /// **'Offline snapshot: saved records may be up to 24 hours old.'**
  String get msg_Offline_snapshot_saved_records_may_be_up_to_24_hours_old;

  /// No description provided for @msg_Loading_loan_details.
  ///
  /// In en, this message translates to:
  /// **'Loading loan details...'**
  String get msg_Loading_loan_details;

  /// No description provided for @msg_Loading_more.
  ///
  /// In en, this message translates to:
  /// **'Loading more...'**
  String get msg_Loading_more;

  /// No description provided for @msg_Choose_file.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get msg_Choose_file;

  /// No description provided for @msg_Verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get msg_Verifying;

  /// No description provided for @msg_Your_accounts.
  ///
  /// In en, this message translates to:
  /// **'Your accounts'**
  String get msg_Your_accounts;

  /// No description provided for @msg_Choose_a_PDF_JPG_PNG_DOC_or_DOCX_file.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF, JPG, PNG, DOC, or DOCX file.'**
  String get msg_Choose_a_PDF_JPG_PNG_DOC_or_DOCX_file;

  /// No description provided for @msg_Sign_out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get msg_Sign_out;

  /// No description provided for @msg_Uploading_document.
  ///
  /// In en, this message translates to:
  /// **'Uploading document...'**
  String get msg_Uploading_document;

  /// No description provided for @msg_Gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get msg_Gender;

  /// No description provided for @msg_Retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get msg_Retry;

  /// No description provided for @msg_Document_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Document unavailable'**
  String get msg_Document_unavailable;

  /// No description provided for @msg_Your_finances_within_reach.
  ///
  /// In en, this message translates to:
  /// **'Your finances,\nwithin reach.'**
  String get msg_Your_finances_within_reach;

  /// No description provided for @msg_New_to_mobile_banking_Register_your_account.
  ///
  /// In en, this message translates to:
  /// **'New to mobile banking? Register your account'**
  String get msg_New_to_mobile_banking_Register_your_account;

  /// No description provided for @msg_Hide_password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get msg_Hide_password;

  /// No description provided for @msg_Payment_instructions_are_not_available_for_this_loan_yet.
  ///
  /// In en, this message translates to:
  /// **'Payment instructions are not available for this loan yet.'**
  String get msg_Payment_instructions_are_not_available_for_this_loan_yet;

  /// No description provided for @msg_Upload_a_KYC_document_when_you_are_ready_Your_files_are_stored_privately.
  ///
  /// In en, this message translates to:
  /// **'Upload a KYC document when you are ready. Your files are stored privately.'**
  String
  get msg_Upload_a_KYC_document_when_you_are_ready_Your_files_are_stored_privately;

  /// No description provided for @msg_This_screen_is_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This screen is unavailable.'**
  String get msg_This_screen_is_unavailable;

  /// No description provided for @msg_Fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get msg_Fees;

  /// No description provided for @msg_Check_your_phone.
  ///
  /// In en, this message translates to:
  /// **'Check your\nphone.'**
  String get msg_Check_your_phone;

  /// No description provided for @msg_Applications_you_submit_appear_here_with_their_current_status.
  ///
  /// In en, this message translates to:
  /// **'Applications you submit appear here with their current status.'**
  String get msg_Applications_you_submit_appear_here_with_their_current_status;

  /// No description provided for @msg_Loan_application.
  ///
  /// In en, this message translates to:
  /// **'Loan application'**
  String get msg_Loan_application;

  /// No description provided for @msg_Editing_is_paused_because_the_server_may_have_received_this_application_Retry_with_the_same_request_or_check_your_application_list.
  ///
  /// In en, this message translates to:
  /// **'Editing is paused because the server may have received this application. Retry with the same request or check your application list.'**
  String
  get msg_Editing_is_paused_because_the_server_may_have_received_this_application_Retry_with_the_same_request_or_check_your_application_list;

  /// No description provided for @msg_Email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get msg_Email;

  /// No description provided for @msg_Principal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get msg_Principal;

  /// No description provided for @msg_Choose_your_payment_provider.
  ///
  /// In en, this message translates to:
  /// **'Choose your payment provider'**
  String get msg_Choose_your_payment_provider;

  /// No description provided for @msg_Next_repayment_due.
  ///
  /// In en, this message translates to:
  /// **'Next repayment due'**
  String get msg_Next_repayment_due;

  /// No description provided for @msg_Loan_request.
  ///
  /// In en, this message translates to:
  /// **'Loan request'**
  String get msg_Loan_request;

  /// No description provided for @msg_No_upcoming_due_date_available.
  ///
  /// In en, this message translates to:
  /// **'No upcoming due date available'**
  String get msg_No_upcoming_due_date_available;

  /// No description provided for @msg_Interest_rate.
  ///
  /// In en, this message translates to:
  /// **'Interest rate'**
  String get msg_Interest_rate;

  /// No description provided for @msg_Add_a_document.
  ///
  /// In en, this message translates to:
  /// **'Add a document'**
  String get msg_Add_a_document;

  /// No description provided for @msg_Interest_method.
  ///
  /// In en, this message translates to:
  /// **'Interest method'**
  String get msg_Interest_method;

  /// No description provided for @msg_3_Documents.
  ///
  /// In en, this message translates to:
  /// **'3. Documents'**
  String get msg_3_Documents;

  /// No description provided for @msg_Unable_to_refresh_this_section_right_now.
  ///
  /// In en, this message translates to:
  /// **'Unable to refresh this section right now.'**
  String get msg_Unable_to_refresh_this_section_right_now;

  /// No description provided for @msg_Offline_snapshot_saved_loan_details_may_be_up_to_24_hours_old.
  ///
  /// In en, this message translates to:
  /// **'Offline snapshot: saved loan details may be up to 24 hours old.'**
  String get msg_Offline_snapshot_saved_loan_details_may_be_up_to_24_hours_old;

  /// No description provided for @msg_Unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get msg_Unavailable;

  /// No description provided for @msg_Monthly_income.
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get msg_Monthly_income;

  /// No description provided for @msg_Application_details.
  ///
  /// In en, this message translates to:
  /// **'Application details'**
  String get msg_Application_details;

  /// No description provided for @msg_Send_reset_code.
  ///
  /// In en, this message translates to:
  /// **'Send reset code'**
  String get msg_Send_reset_code;

  /// No description provided for @msg_Loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get msg_Loans;

  /// No description provided for @msg_Loan_balances.
  ///
  /// In en, this message translates to:
  /// **'Loan balances'**
  String get msg_Loan_balances;

  /// No description provided for @msg_Email_address.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get msg_Email_address;

  /// No description provided for @msg_1_Loan_request.
  ///
  /// In en, this message translates to:
  /// **'1. Loan request'**
  String get msg_1_Loan_request;

  /// No description provided for @msg_Repayment_history.
  ///
  /// In en, this message translates to:
  /// **'Repayment history'**
  String get msg_Repayment_history;

  /// No description provided for @msg_Try_again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get msg_Try_again;

  /// No description provided for @msg_Total_paid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get msg_Total_paid;

  /// No description provided for @msg_Unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get msg_Unknown;

  /// No description provided for @msg_Grace_period.
  ///
  /// In en, this message translates to:
  /// **'Grace period'**
  String get msg_Grace_period;

  /// No description provided for @msg_Repayment_schedule.
  ///
  /// In en, this message translates to:
  /// **'Repayment schedule'**
  String get msg_Repayment_schedule;

  /// No description provided for @msg_Loan_statement.
  ///
  /// In en, this message translates to:
  /// **'Loan statement'**
  String get msg_Loan_statement;

  /// No description provided for @msg_Loading_payment_information.
  ///
  /// In en, this message translates to:
  /// **'Loading payment information...'**
  String get msg_Loading_payment_information;

  /// No description provided for @msg_Total_outstanding.
  ///
  /// In en, this message translates to:
  /// **'Total outstanding'**
  String get msg_Total_outstanding;

  /// No description provided for @msg_Six_digit_code.
  ///
  /// In en, this message translates to:
  /// **'Six-digit code'**
  String get msg_Six_digit_code;

  /// No description provided for @msg_Cancel_draft.
  ///
  /// In en, this message translates to:
  /// **'Cancel draft'**
  String get msg_Cancel_draft;

  /// No description provided for @msg_Cancel_and_return_to_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Cancel and return to sign in'**
  String get msg_Cancel_and_return_to_sign_in;

  /// No description provided for @msg_Account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get msg_Account;

  /// No description provided for @msg_Forgot_password.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get msg_Forgot_password;

  /// No description provided for @msg_Amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get msg_Amount;

  /// No description provided for @msg_Control_number_copied.
  ///
  /// In en, this message translates to:
  /// **'Control number copied.'**
  String get msg_Control_number_copied;

  /// No description provided for @msg_Customer_number.
  ///
  /// In en, this message translates to:
  /// **'Customer number'**
  String get msg_Customer_number;

  /// No description provided for @msg_Confirm_new_password.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get msg_Confirm_new_password;

  /// No description provided for @msg_Requested_amount.
  ///
  /// In en, this message translates to:
  /// **'Requested amount'**
  String get msg_Requested_amount;

  /// No description provided for @msg_Your_account.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get msg_Your_account;

  /// No description provided for @msg_Interest_frequency.
  ///
  /// In en, this message translates to:
  /// **'Interest frequency'**
  String get msg_Interest_frequency;

  /// No description provided for @msg_Amount_due.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get msg_Amount_due;

  /// No description provided for @msg_Accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get msg_Accounts;

  /// No description provided for @msg_Load_more_applications.
  ///
  /// In en, this message translates to:
  /// **'Load more applications'**
  String get msg_Load_more_applications;

  /// No description provided for @msg_Uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get msg_Uploading;

  /// No description provided for @msg_This_PDF_could_not_be_displayed_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'This PDF could not be displayed. Please try again.'**
  String get msg_This_PDF_could_not_be_displayed_Please_try_again;

  /// No description provided for @msg_Posted_repayments_for_this_loan_will_appear_here.
  ///
  /// In en, this message translates to:
  /// **'Posted repayments for this loan will appear here.'**
  String get msg_Posted_repayments_for_this_loan_will_appear_here;

  /// No description provided for @msg_Enter_a_valid_term.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid term.'**
  String get msg_Enter_a_valid_term;

  /// No description provided for @msg_KYC_documents.
  ///
  /// In en, this message translates to:
  /// **'KYC documents'**
  String get msg_KYC_documents;

  /// No description provided for @msg_Account_activity.
  ///
  /// In en, this message translates to:
  /// **'Account activity'**
  String get msg_Account_activity;

  /// No description provided for @msg_Your_financial_overview_is_not_configured.
  ///
  /// In en, this message translates to:
  /// **'Your financial overview is not configured.'**
  String get msg_Your_financial_overview_is_not_configured;

  /// No description provided for @msg_Restoring_your_session.
  ///
  /// In en, this message translates to:
  /// **'Restoring your session...'**
  String get msg_Restoring_your_session;

  /// No description provided for @msg_SMS_verification_code.
  ///
  /// In en, this message translates to:
  /// **'SMS verification code'**
  String get msg_SMS_verification_code;

  /// No description provided for @msg_Mark_all_read.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get msg_Mark_all_read;

  /// No description provided for @msg_Verify_code.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get msg_Verify_code;

  /// No description provided for @msg_Choose_a_password_with_at_least_8_characters_uppercase_and_lowercase_letters_and_a_number.
  ///
  /// In en, this message translates to:
  /// **'Choose a password with at least 8 characters, uppercase and lowercase letters, and a number.'**
  String
  get msg_Choose_a_password_with_at_least_8_characters_uppercase_and_lowercase_letters_and_a_number;

  /// No description provided for @msg_Pay_your_loan.
  ///
  /// In en, this message translates to:
  /// **'Pay your loan'**
  String get msg_Pay_your_loan;

  /// No description provided for @msg_This_loan_product_is_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This loan product is unavailable.'**
  String get msg_This_loan_product_is_unavailable;

  /// No description provided for @msg_Unable_to_copy_the_control_number.
  ///
  /// In en, this message translates to:
  /// **'Unable to copy the control number.'**
  String get msg_Unable_to_copy_the_control_number;

  /// No description provided for @msg_Repayment_frequency.
  ///
  /// In en, this message translates to:
  /// **'Repayment frequency'**
  String get msg_Repayment_frequency;

  /// No description provided for @msg_Page_not_found.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get msg_Page_not_found;

  /// No description provided for @msg_Payment_security.
  ///
  /// In en, this message translates to:
  /// **'Payment security'**
  String get msg_Payment_security;

  /// No description provided for @msg_Signed_out_on_this_device_Reconnect_to_revoke_your_server_session.
  ///
  /// In en, this message translates to:
  /// **'Signed out on this device. Reconnect to revoke your server session.'**
  String
  get msg_Signed_out_on_this_device_Reconnect_to_revoke_your_server_session;

  /// No description provided for @msg_Not_available.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get msg_Not_available;

  /// No description provided for @msg_Edit_profile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get msg_Edit_profile;

  /// No description provided for @msg_Mark_as_read.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get msg_Mark_as_read;

  /// No description provided for @msg_2_Monthly_declarations.
  ///
  /// In en, this message translates to:
  /// **'2. Monthly declarations'**
  String get msg_2_Monthly_declarations;

  /// No description provided for @msg_Sending_code.
  ///
  /// In en, this message translates to:
  /// **'Sending code...'**
  String get msg_Sending_code;

  /// No description provided for @msg_Enter_an_amount_within_this_product_range.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount within this product range.'**
  String get msg_Enter_an_amount_within_this_product_range;

  /// No description provided for @msg_Back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get msg_Back;

  /// No description provided for @msg_Penalties.
  ///
  /// In en, this message translates to:
  /// **'Penalties'**
  String get msg_Penalties;

  /// No description provided for @msg_All_repayments.
  ///
  /// In en, this message translates to:
  /// **'All repayments'**
  String get msg_All_repayments;

  /// No description provided for @msg_Document_uploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded.'**
  String get msg_Document_uploaded;

  /// No description provided for @msg_Include_both_uppercase_and_lowercase_letters.
  ///
  /// In en, this message translates to:
  /// **'Include both uppercase and lowercase letters.'**
  String get msg_Include_both_uppercase_and_lowercase_letters;

  /// No description provided for @msg_ACCOUNT_RECOVERY.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT RECOVERY'**
  String get msg_ACCOUNT_RECOVERY;

  /// No description provided for @msg_Enter_your_customer_number.
  ///
  /// In en, this message translates to:
  /// **'Enter your customer number.'**
  String get msg_Enter_your_customer_number;

  /// No description provided for @msg_Create_your_password.
  ///
  /// In en, this message translates to:
  /// **'Create your\npassword.'**
  String get msg_Create_your_password;

  /// No description provided for @msg_Copy_exact_number.
  ///
  /// In en, this message translates to:
  /// **'Copy exact number'**
  String get msg_Copy_exact_number;

  /// No description provided for @msg_View_your_loan_and_savings_records_in_one_place.
  ///
  /// In en, this message translates to:
  /// **'View your loan and savings records in one place.'**
  String get msg_View_your_loan_and_savings_records_in_one_place;

  /// No description provided for @msg_Payment_information_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Payment information unavailable'**
  String get msg_Payment_information_unavailable;

  /// No description provided for @msg_Document_type.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get msg_Document_type;

  /// No description provided for @msg_Sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get msg_Sign_in;

  /// No description provided for @msg_Notifications_are_not_configured.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not configured.'**
  String get msg_Notifications_are_not_configured;

  /// No description provided for @msg_Loading_your_financial_overview.
  ///
  /// In en, this message translates to:
  /// **'Loading your financial overview...'**
  String get msg_Loading_your_financial_overview;

  /// No description provided for @msg_Latest_provider_payment.
  ///
  /// In en, this message translates to:
  /// **'Latest provider payment: '**
  String get msg_Latest_provider_payment;

  /// No description provided for @msg_View_and_apply.
  ///
  /// In en, this message translates to:
  /// **'View and apply'**
  String get msg_View_and_apply;

  /// No description provided for @msg_This_application_is_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This application is unavailable.'**
  String get msg_This_application_is_unavailable;

  /// No description provided for @msg_Notifications_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications unavailable'**
  String get msg_Notifications_unavailable;

  /// No description provided for @msg_Savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get msg_Savings;

  /// No description provided for @msg_Disbursed.
  ///
  /// In en, this message translates to:
  /// **'Disbursed'**
  String get msg_Disbursed;

  /// No description provided for @msg_Enter_your_verification_code.
  ///
  /// In en, this message translates to:
  /// **'Enter your\nverification code.'**
  String get msg_Enter_your_verification_code;

  /// No description provided for @msg_No_transactions_yet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get msg_No_transactions_yet;

  /// No description provided for @msg_Create_password.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get msg_Create_password;

  /// No description provided for @msg_This_loan_is_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This loan is unavailable.'**
  String get msg_This_loan_is_unavailable;

  /// No description provided for @msg_Control_number.
  ///
  /// In en, this message translates to:
  /// **'Control number'**
  String get msg_Control_number;

  /// No description provided for @msg_Customer_number_or_password_is_incorrect.
  ///
  /// In en, this message translates to:
  /// **'Customer number or password is incorrect.'**
  String get msg_Customer_number_or_password_is_incorrect;

  /// No description provided for @msg_Loading_PDF.
  ///
  /// In en, this message translates to:
  /// **'Loading PDF...'**
  String get msg_Loading_PDF;

  /// No description provided for @msg_Loan_details.
  ///
  /// In en, this message translates to:
  /// **'Loan details'**
  String get msg_Loan_details;

  /// No description provided for @msg_No_application_specific_document_requirements_are_configured.
  ///
  /// In en, this message translates to:
  /// **'No application-specific document requirements are configured.'**
  String get msg_No_application_specific_document_requirements_are_configured;

  /// No description provided for @msg_Update_contact_details.
  ///
  /// In en, this message translates to:
  /// **'Update contact details'**
  String get msg_Update_contact_details;

  /// No description provided for @msg_Phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get msg_Phone;

  /// No description provided for @msg_View_application_status.
  ///
  /// In en, this message translates to:
  /// **'View application status'**
  String get msg_View_application_status;

  /// No description provided for @msg_Enter_a_term_within_this_product_range.
  ///
  /// In en, this message translates to:
  /// **'Enter a term within this product range.'**
  String get msg_Enter_a_term_within_this_product_range;

  /// No description provided for @msg_Amount_range.
  ///
  /// In en, this message translates to:
  /// **'Amount range'**
  String get msg_Amount_range;

  /// No description provided for @msg_Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get msg_Cancel;

  /// No description provided for @msg_Enter_your_customer_number_If_the_account_is_eligible_a_reset_code_will_be_sent_to_the_phone_number_on_file.
  ///
  /// In en, this message translates to:
  /// **'Enter your customer number. If the account is eligible, a reset code will be sent to the phone number on file.'**
  String
  get msg_Enter_your_customer_number_If_the_account_is_eligible_a_reset_code_will_be_sent_to_the_phone_number_on_file;

  /// No description provided for @msg_Submitting_is_not_approval.
  ///
  /// In en, this message translates to:
  /// **'Submitting is not approval.'**
  String get msg_Submitting_is_not_approval;

  /// No description provided for @msg_Please_check_the_submitted_information.
  ///
  /// In en, this message translates to:
  /// **'Please check the submitted information.'**
  String get msg_Please_check_the_submitted_information;

  /// No description provided for @msg_Savings_accounts.
  ///
  /// In en, this message translates to:
  /// **'Savings accounts'**
  String get msg_Savings_accounts;

  /// No description provided for @msg_Loading_notifications.
  ///
  /// In en, this message translates to:
  /// **'Loading notifications...'**
  String get msg_Loading_notifications;

  /// No description provided for @msg_No_loans_yet.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get msg_No_loans_yet;

  /// No description provided for @msg_Profile_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Profile unavailable'**
  String get msg_Profile_unavailable;

  /// No description provided for @msg_Male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get msg_Male;

  /// No description provided for @msg_Financial_overview_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Financial overview unavailable'**
  String get msg_Financial_overview_unavailable;

  /// No description provided for @msg_VERIFY_RESET_REQUEST.
  ///
  /// In en, this message translates to:
  /// **'VERIFY RESET REQUEST'**
  String get msg_VERIFY_RESET_REQUEST;

  /// No description provided for @msg_FIRST_TIME_SETUP.
  ///
  /// In en, this message translates to:
  /// **'FIRST-TIME SETUP'**
  String get msg_FIRST_TIME_SETUP;

  /// No description provided for @msg_Use_at_least_8_characters.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get msg_Use_at_least_8_characters;

  /// No description provided for @msg_Upload_to_KYC_documents.
  ///
  /// In en, this message translates to:
  /// **'Upload to KYC documents'**
  String get msg_Upload_to_KYC_documents;

  /// No description provided for @msg_Decision_note.
  ///
  /// In en, this message translates to:
  /// **'Decision note'**
  String get msg_Decision_note;

  /// No description provided for @msg_The_request_was_cancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get msg_The_request_was_cancelled;

  /// No description provided for @msg_Enter_your_password.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get msg_Enter_your_password;

  /// No description provided for @msg_Loan_terms.
  ///
  /// In en, this message translates to:
  /// **'Loan terms'**
  String get msg_Loan_terms;

  /// No description provided for @msg_Verify_reset_code.
  ///
  /// In en, this message translates to:
  /// **'Verify reset code'**
  String get msg_Verify_reset_code;

  /// No description provided for @msg_Amount_paid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get msg_Amount_paid;

  /// No description provided for @msg_Address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get msg_Address;

  /// No description provided for @msg_You_are_all_caught_up.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get msg_You_are_all_caught_up;

  /// No description provided for @msg_No_sign_in_activity.
  ///
  /// In en, this message translates to:
  /// **'No sign-in activity'**
  String get msg_No_sign_in_activity;

  /// No description provided for @msg_Reset_your_password.
  ///
  /// In en, this message translates to:
  /// **'Reset your\npassword.'**
  String get msg_Reset_your_password;

  /// No description provided for @msg_The_service_returned_an_invalid_response_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'The service returned an invalid response. Please try again.'**
  String get msg_The_service_returned_an_invalid_response_Please_try_again;

  /// No description provided for @msg_Loan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get msg_Loan;

  /// No description provided for @msg_WELCOME_BACK.
  ///
  /// In en, this message translates to:
  /// **'WELCOME BACK'**
  String get msg_WELCOME_BACK;

  /// No description provided for @msg_Term_range.
  ///
  /// In en, this message translates to:
  /// **'Term range'**
  String get msg_Term_range;

  /// No description provided for @msg_Activate_your_mobile_access.
  ///
  /// In en, this message translates to:
  /// **'Activate your\nmobile access.'**
  String get msg_Activate_your_mobile_access;

  /// No description provided for @msg_Your_profile_is_not_available_right_now.
  ///
  /// In en, this message translates to:
  /// **'Your profile is not available right now.'**
  String get msg_Your_profile_is_not_available_right_now;

  /// No description provided for @msg_Choose_photo.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get msg_Choose_photo;

  /// No description provided for @msg_Current_application_status.
  ///
  /// In en, this message translates to:
  /// **'Current application status'**
  String get msg_Current_application_status;

  /// No description provided for @msg_Take_photo.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get msg_Take_photo;

  /// No description provided for @msg_Loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get msg_Loading;

  /// No description provided for @msg_Outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get msg_Outstanding;

  /// No description provided for @msg_Retry_submission.
  ///
  /// In en, this message translates to:
  /// **'Retry submission'**
  String get msg_Retry_submission;

  /// No description provided for @msg_Already_registered_Sign_in.
  ///
  /// In en, this message translates to:
  /// **'Already registered? Sign in'**
  String get msg_Already_registered_Sign_in;

  /// No description provided for @msg_Upload_document.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get msg_Upload_document;

  /// No description provided for @msg_Choose_a_document_type.
  ///
  /// In en, this message translates to:
  /// **'Choose a document type.'**
  String get msg_Choose_a_document_type;

  /// No description provided for @msg_Checking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get msg_Checking;

  /// No description provided for @msg_Available_products.
  ///
  /// In en, this message translates to:
  /// **'Available products'**
  String get msg_Available_products;

  /// No description provided for @msg_No_expiry_information_was_provided.
  ///
  /// In en, this message translates to:
  /// **'No expiry information was provided.'**
  String get msg_No_expiry_information_was_provided;

  /// No description provided for @msg_Enter_your_monthly_income_and_expenses_Your_institution_validates_these_figures_when_you_submit.
  ///
  /// In en, this message translates to:
  /// **'Enter your monthly income and expenses. Your institution validates these figures when you submit.'**
  String
  get msg_Enter_your_monthly_income_and_expenses_Your_institution_validates_these_figures_when_you_submit;

  /// No description provided for @msg_An_unexpected_error_occurred.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get msg_An_unexpected_error_occurred;

  /// No description provided for @msg_The_verification_response_was_invalid_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'The verification response was invalid. Please try again.'**
  String get msg_The_verification_response_was_invalid_Please_try_again;

  /// No description provided for @msg_Transactions_for_this_savings_account_will_appear_here.
  ///
  /// In en, this message translates to:
  /// **'Transactions for this savings account will appear here.'**
  String get msg_Transactions_for_this_savings_account_will_appear_here;

  /// No description provided for @msg_Application_received.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get msg_Application_received;

  /// No description provided for @msg_Monthly_declarations.
  ///
  /// In en, this message translates to:
  /// **'Monthly declarations'**
  String get msg_Monthly_declarations;

  /// No description provided for @msg_Save_changes.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get msg_Save_changes;

  /// No description provided for @msg_Cancel_draft_application.
  ///
  /// In en, this message translates to:
  /// **'Cancel draft application?'**
  String get msg_Cancel_draft_application;

  /// No description provided for @msg_Payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get msg_Payments;

  /// No description provided for @msg_Offline_snapshot_saved_data_may_be_up_to_24_hours_old.
  ///
  /// In en, this message translates to:
  /// **'Offline snapshot: saved data may be up to 24 hours old.'**
  String get msg_Offline_snapshot_saved_data_may_be_up_to_24_hours_old;

  /// No description provided for @msg_Your_control_number_request_was_received_Refresh_to_check_availability.
  ///
  /// In en, this message translates to:
  /// **'Your control-number request was received. Refresh to check availability.'**
  String
  get msg_Your_control_number_request_was_received_Refresh_to_check_availability;

  /// No description provided for @msg_Maturity_date.
  ///
  /// In en, this message translates to:
  /// **'Maturity date'**
  String get msg_Maturity_date;

  /// No description provided for @msg_Load_more.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get msg_Load_more;

  /// No description provided for @msg_Balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get msg_Balance;

  /// No description provided for @msg_Review_application.
  ///
  /// In en, this message translates to:
  /// **'Review application'**
  String get msg_Review_application;

  /// No description provided for @msg_Login_history.
  ///
  /// In en, this message translates to:
  /// **'Login history'**
  String get msg_Login_history;

  /// No description provided for @msg_No_documents_yet.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get msg_No_documents_yet;

  /// No description provided for @msg_VERIFY_YOUR_NUMBER.
  ///
  /// In en, this message translates to:
  /// **'VERIFY YOUR NUMBER'**
  String get msg_VERIFY_YOUR_NUMBER;

  /// No description provided for @msg_Choose_an_image_no_larger_than_2_MB.
  ///
  /// In en, this message translates to:
  /// **'Choose an image no larger than 2 MB.'**
  String get msg_Choose_an_image_no_larger_than_2_MB;

  /// No description provided for @msg_View_loan_statement.
  ///
  /// In en, this message translates to:
  /// **'View loan statement'**
  String get msg_View_loan_statement;

  /// No description provided for @msg_The_server_returned_an_invalid_PDF_document.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid PDF document.'**
  String get msg_The_server_returned_an_invalid_PDF_document;

  /// No description provided for @msg_Loading_application.
  ///
  /// In en, this message translates to:
  /// **'Loading application...'**
  String get msg_Loading_application;

  /// No description provided for @msg_Choose_a_new_password.
  ///
  /// In en, this message translates to:
  /// **'Choose a new\npassword.'**
  String get msg_Choose_a_new_password;

  /// No description provided for @msg_Language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get msg_Language;

  /// No description provided for @msg_English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get msg_English;

  /// No description provided for @msg_Kiswahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get msg_Kiswahili;

  /// No description provided for @msg_Status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get msg_Status;

  /// No description provided for @msg_Date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get msg_Date;

  /// No description provided for @msg_Opened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get msg_Opened;

  /// No description provided for @msg_Payment_provider.
  ///
  /// In en, this message translates to:
  /// **'Payment provider:'**
  String get msg_Payment_provider;

  /// No description provided for @msg_Generated.
  ///
  /// In en, this message translates to:
  /// **'Generated:'**
  String get msg_Generated;

  /// No description provided for @msg_Repayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get msg_Repayment;

  /// No description provided for @msg_Installment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get msg_Installment;

  /// No description provided for @msg_Step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get msg_Step;

  /// No description provided for @msg_Refresh_failed.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed:'**
  String get msg_Refresh_failed;

  /// No description provided for @msg_Expires.
  ///
  /// In en, this message translates to:
  /// **'Expires:'**
  String get msg_Expires;

  /// No description provided for @msg_Allowed_range.
  ///
  /// In en, this message translates to:
  /// **'Allowed range:'**
  String get msg_Allowed_range;

  /// No description provided for @msg_A_code_will_be_sent_to_verify_a_new_number.
  ///
  /// In en, this message translates to:
  /// **'A code will be sent to verify a new number.'**
  String get msg_A_code_will_be_sent_to_verify_a_new_number;

  /// No description provided for @msg_Enter_valid_monthly_income_zero_or_more.
  ///
  /// In en, this message translates to:
  /// **'Enter valid monthly income (zero or more).'**
  String get msg_Enter_valid_monthly_income_zero_or_more;

  /// No description provided for @msg_Enter_valid_monthly_expenses_zero_or_more.
  ///
  /// In en, this message translates to:
  /// **'Enter valid monthly expenses (zero or more).'**
  String get msg_Enter_valid_monthly_expenses_zero_or_more;

  /// No description provided for @msg_Monthly_income_is_above_the_allowed_limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly income is above the allowed limit.'**
  String get msg_Monthly_income_is_above_the_allowed_limit;

  /// No description provided for @msg_Monthly_expenses_are_above_the_allowed_limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly expenses are above the allowed limit.'**
  String get msg_Monthly_expenses_are_above_the_allowed_limit;

  /// No description provided for @msg_Enter_a_non_negative_amount_with_up_to_two_decimals.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative amount with up to two decimals.'**
  String get msg_Enter_a_non_negative_amount_with_up_to_two_decimals;

  /// No description provided for @msg_NIDA_ID.
  ///
  /// In en, this message translates to:
  /// **'NIDA ID'**
  String get msg_NIDA_ID;

  /// No description provided for @msg_Driving_license.
  ///
  /// In en, this message translates to:
  /// **'Driving license'**
  String get msg_Driving_license;

  /// No description provided for @msg_Birth_certificate.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate'**
  String get msg_Birth_certificate;

  /// No description provided for @msg_School_certificate.
  ///
  /// In en, this message translates to:
  /// **'School certificate'**
  String get msg_School_certificate;

  /// No description provided for @msg_Voter_ID.
  ///
  /// In en, this message translates to:
  /// **'Voter ID'**
  String get msg_Voter_ID;

  /// No description provided for @msg_Other_official_government_document.
  ///
  /// In en, this message translates to:
  /// **'Other official government document'**
  String get msg_Other_official_government_document;

  /// No description provided for @msg_Pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get msg_Pending;

  /// No description provided for @msg_Approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get msg_Approved;

  /// No description provided for @msg_Rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get msg_Rejected;

  /// No description provided for @msg_Cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get msg_Cancelled;

  /// No description provided for @msg_Canceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get msg_Canceled;

  /// No description provided for @msg_Active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get msg_Active;

  /// No description provided for @msg_Closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get msg_Closed;

  /// No description provided for @msg_Completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get msg_Completed;

  /// No description provided for @msg_Review_completed.
  ///
  /// In en, this message translates to:
  /// **'Review completed'**
  String get msg_Review_completed;

  /// No description provided for @msg_Paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get msg_Paid;

  /// No description provided for @msg_Overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get msg_Overdue;

  /// No description provided for @msg_Partially_paid.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get msg_Partially_paid;

  /// No description provided for @msg_Under_review.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get msg_Under_review;

  /// No description provided for @msg_Submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get msg_Submitted;

  /// No description provided for @msg_Processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get msg_Processing;

  /// No description provided for @msg_Successful.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get msg_Successful;

  /// No description provided for @msg_Failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get msg_Failed;

  /// No description provided for @msg_Confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get msg_Confirmed;

  /// No description provided for @msg_Not_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get msg_Not_confirmed;

  /// No description provided for @msg_Day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get msg_Day;

  /// No description provided for @msg_Days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get msg_Days;

  /// No description provided for @msg_Week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get msg_Week;

  /// No description provided for @msg_Weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get msg_Weeks;

  /// No description provided for @msg_Month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get msg_Month;

  /// No description provided for @msg_Months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get msg_Months;

  /// No description provided for @msg_Year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get msg_Year;

  /// No description provided for @msg_Years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get msg_Years;

  /// No description provided for @msg_Daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get msg_Daily;

  /// No description provided for @msg_Weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get msg_Weekly;

  /// No description provided for @msg_Monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get msg_Monthly;

  /// No description provided for @msg_Quarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get msg_Quarterly;

  /// No description provided for @msg_Annually.
  ///
  /// In en, this message translates to:
  /// **'Annually'**
  String get msg_Annually;

  /// No description provided for @msg_Annual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get msg_Annual;

  /// No description provided for @msg_Simple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get msg_Simple;

  /// No description provided for @msg_Compound.
  ///
  /// In en, this message translates to:
  /// **'Compound'**
  String get msg_Compound;

  /// No description provided for @msg_Flat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get msg_Flat;

  /// No description provided for @msg_Reducing_balance.
  ///
  /// In en, this message translates to:
  /// **'Reducing balance'**
  String get msg_Reducing_balance;

  /// No description provided for @msg_Declining_balance.
  ///
  /// In en, this message translates to:
  /// **'Declining balance'**
  String get msg_Declining_balance;

  /// No description provided for @msg_Login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get msg_Login;

  /// No description provided for @msg_Logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get msg_Logout;

  /// No description provided for @msg_Password_changed.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get msg_Password_changed;

  /// No description provided for @msg_Profile_updated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get msg_Profile_updated;

  /// No description provided for @msg_Payment_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get msg_Payment_confirmed;

  /// No description provided for @msg_Payment_not_confirmed_reconciliation_required.
  ///
  /// In en, this message translates to:
  /// **'Payment not confirmed - reconciliation required'**
  String get msg_Payment_not_confirmed_reconciliation_required;

  /// No description provided for @msg_Payment_pending_confirmation.
  ///
  /// In en, this message translates to:
  /// **'Payment pending confirmation'**
  String get msg_Payment_pending_confirmation;

  /// No description provided for @msg_Payment_status_unknown.
  ///
  /// In en, this message translates to:
  /// **'Payment status unknown'**
  String get msg_Payment_status_unknown;

  /// No description provided for @msg_Under_Review.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get msg_Under_Review;

  /// No description provided for @msg_Partially_Paid.
  ///
  /// In en, this message translates to:
  /// **'Partially Paid'**
  String get msg_Partially_Paid;

  /// No description provided for @msg_Payment_Pending.
  ///
  /// In en, this message translates to:
  /// **'Payment Pending'**
  String get msg_Payment_Pending;

  /// No description provided for @msg_Payment_Confirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment Confirmed'**
  String get msg_Payment_Confirmed;

  /// No description provided for @msg_Payment_Failed.
  ///
  /// In en, this message translates to:
  /// **'Payment Failed'**
  String get msg_Payment_Failed;

  /// No description provided for @msg_Pending_Confirmation.
  ///
  /// In en, this message translates to:
  /// **'Pending Confirmation'**
  String get msg_Pending_Confirmation;

  /// No description provided for @msg_Reducing_Balance.
  ///
  /// In en, this message translates to:
  /// **'Reducing Balance'**
  String get msg_Reducing_Balance;

  /// No description provided for @msg_Declining_Balance.
  ///
  /// In en, this message translates to:
  /// **'Declining Balance'**
  String get msg_Declining_Balance;

  /// No description provided for @msg_Flat_Rate.
  ///
  /// In en, this message translates to:
  /// **'Flat Rate'**
  String get msg_Flat_Rate;

  /// No description provided for @msg_Deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get msg_Deposit;

  /// No description provided for @msg_Withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get msg_Withdrawal;

  /// No description provided for @msg_Transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get msg_Transfer;

  /// No description provided for @msg_Cash_Deposit.
  ///
  /// In en, this message translates to:
  /// **'Cash Deposit'**
  String get msg_Cash_Deposit;

  /// No description provided for @msg_Cash_Withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Cash Withdrawal'**
  String get msg_Cash_Withdrawal;

  /// No description provided for @msg_Something_went_wrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get msg_Something_went_wrong;

  /// No description provided for @msg_Confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get msg_Confirm;

  /// No description provided for @msg_Unable_to_sign_in_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign in. Please try again.'**
  String get msg_Unable_to_sign_in_Please_try_again;

  /// No description provided for @msg_Unable_to_start_password_reset_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to start password reset. Please try again.'**
  String get msg_Unable_to_start_password_reset_Please_try_again;

  /// No description provided for @msg_Unable_to_verify_the_code_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify the code. Please try again.'**
  String get msg_Unable_to_verify_the_code_Please_try_again;

  /// No description provided for @msg_Unable_to_resend_the_code_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to resend the code. Please try again.'**
  String get msg_Unable_to_resend_the_code_Please_try_again;

  /// No description provided for @msg_Unable_to_send_a_code_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to send a code. Please try again.'**
  String get msg_Unable_to_send_a_code_Please_try_again;

  /// No description provided for @msg_Unable_to_finish_registration_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to finish registration. Please try again.'**
  String get msg_Unable_to_finish_registration_Please_try_again;

  /// No description provided for @msg_Your_reset_request_has_expired_Please_start_again.
  ///
  /// In en, this message translates to:
  /// **'Your reset request has expired. Please start again.'**
  String get msg_Your_reset_request_has_expired_Please_start_again;

  /// No description provided for @msg_Unable_to_reset_your_password_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to reset your password. Please try again.'**
  String get msg_Unable_to_reset_your_password_Please_try_again;

  /// No description provided for @msg_Unable_to_load_your_documents_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your documents. Please try again.'**
  String get msg_Unable_to_load_your_documents_Please_try_again;

  /// No description provided for @msg_Unable_to_select_that_file_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to select that file. Please try again.'**
  String get msg_Unable_to_select_that_file_Please_try_again;

  /// No description provided for @msg_Choose_a_document_to_upload.
  ///
  /// In en, this message translates to:
  /// **'Choose a document to upload.'**
  String get msg_Choose_a_document_to_upload;

  /// No description provided for @msg_Unable_to_upload_the_document_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to upload the document. Please try again.'**
  String get msg_Unable_to_upload_the_document_Please_try_again;

  /// No description provided for @msg_Unable_to_load_your_financial_overview.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your financial overview.'**
  String get msg_Unable_to_load_your_financial_overview;

  /// No description provided for @msg_Unable_to_load_loan_products_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load loan products. Please try again.'**
  String get msg_Unable_to_load_loan_products_Please_try_again;

  /// No description provided for @msg_This_loan_product_is_no_longer_available.
  ///
  /// In en, this message translates to:
  /// **'This loan product is no longer available.'**
  String get msg_This_loan_product_is_no_longer_available;

  /// No description provided for @msg_Unable_to_load_this_loan_product_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this loan product. Please try again.'**
  String get msg_Unable_to_load_this_loan_product_Please_try_again;

  /// No description provided for @msg_We_could_not_confirm_the_submission_Retry_the_same_request_to_avoid_creating_a_duplicate.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm the submission. Retry the same request to avoid creating a duplicate.'**
  String
  get msg_We_could_not_confirm_the_submission_Retry_the_same_request_to_avoid_creating_a_duplicate;

  /// No description provided for @msg_Unable_to_load_this_application_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this application. Please try again.'**
  String get msg_Unable_to_load_this_application_Please_try_again;

  /// No description provided for @msg_Unable_to_cancel_this_draft_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to cancel this draft. Please try again.'**
  String get msg_Unable_to_cancel_this_draft_Please_try_again;

  /// No description provided for @msg_Unable_to_load_this_loan_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this loan. Please try again.'**
  String get msg_Unable_to_load_this_loan_Please_try_again;

  /// No description provided for @msg_Unable_to_load_records_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load records. Please try again.'**
  String get msg_Unable_to_load_records_Please_try_again;

  /// No description provided for @msg_Unable_to_load_payment_information.
  ///
  /// In en, this message translates to:
  /// **'Unable to load payment information.'**
  String get msg_Unable_to_load_payment_information;

  /// No description provided for @msg_Unable_to_request_a_control_number.
  ///
  /// In en, this message translates to:
  /// **'Unable to request a control number.'**
  String get msg_Unable_to_request_a_control_number;

  /// No description provided for @msg_Unable_to_verify_payment_status.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify payment status.'**
  String get msg_Unable_to_verify_payment_status;

  /// No description provided for @msg_Unable_to_load_your_profile_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile. Please try again.'**
  String get msg_Unable_to_load_your_profile_Please_try_again;

  /// No description provided for @msg_Unable_to_update_your_profile_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to update your profile. Please try again.'**
  String get msg_Unable_to_update_your_profile_Please_try_again;

  /// No description provided for @msg_Enter_a_different_phone_number_first.
  ///
  /// In en, this message translates to:
  /// **'Enter a different phone number first.'**
  String get msg_Enter_a_different_phone_number_first;

  /// No description provided for @msg_Unable_to_send_the_verification_code.
  ///
  /// In en, this message translates to:
  /// **'Unable to send the verification code.'**
  String get msg_Unable_to_send_the_verification_code;

  /// No description provided for @msg_Phone_number_verified_and_updated.
  ///
  /// In en, this message translates to:
  /// **'Phone number verified and updated.'**
  String get msg_Phone_number_verified_and_updated;

  /// No description provided for @msg_Unable_to_verify_this_phone_number.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify this phone number.'**
  String get msg_Unable_to_verify_this_phone_number;

  /// No description provided for @msg_Unable_to_load_login_history_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load login history. Please try again.'**
  String get msg_Unable_to_load_login_history_Please_try_again;

  /// No description provided for @msg_Contact_support.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get msg_Contact_support;

  /// No description provided for @msg_New_support_request.
  ///
  /// In en, this message translates to:
  /// **'New support request'**
  String get msg_New_support_request;

  /// No description provided for @msg_Subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get msg_Subject;

  /// No description provided for @msg_Category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get msg_Category;

  /// No description provided for @msg_How_can_we_help.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get msg_How_can_we_help;

  /// No description provided for @msg_Sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get msg_Sending;

  /// No description provided for @msg_Send_request.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get msg_Send_request;

  /// No description provided for @msg_Your_support_requests.
  ///
  /// In en, this message translates to:
  /// **'Your support requests'**
  String get msg_Your_support_requests;

  /// No description provided for @msg_No_support_requests_yet.
  ///
  /// In en, this message translates to:
  /// **'No support requests yet.'**
  String get msg_No_support_requests_yet;

  /// No description provided for @msg_Support_conversation.
  ///
  /// In en, this message translates to:
  /// **'Support conversation'**
  String get msg_Support_conversation;

  /// No description provided for @msg_Reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get msg_Reply;

  /// No description provided for @msg_Update_required.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get msg_Update_required;

  /// No description provided for @msg_Install_the_latest_version_to_continue_using_the_FinanceBase_app.
  ///
  /// In en, this message translates to:
  /// **'Install the latest version to continue using the FinanceBase app.'**
  String
  get msg_Install_the_latest_version_to_continue_using_the_FinanceBase_app;

  /// No description provided for @msg_Update_app.
  ///
  /// In en, this message translates to:
  /// **'Update app'**
  String get msg_Update_app;

  /// No description provided for @msg_Attach_a_file_optional.
  ///
  /// In en, this message translates to:
  /// **'Attach a file (optional)'**
  String get msg_Attach_a_file_optional;

  /// No description provided for @msg_Attach_file.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get msg_Attach_file;

  /// No description provided for @msg_Maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get msg_Maintenance;

  /// No description provided for @msg_A_newer_app_version_is_available.
  ///
  /// In en, this message translates to:
  /// **'A newer app version is available.'**
  String get msg_A_newer_app_version_is_available;

  /// No description provided for @msg_Update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get msg_Update;

  /// No description provided for @msg_Dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get msg_Dismiss;

  /// No description provided for @msg_Privacy_and_your_data.
  ///
  /// In en, this message translates to:
  /// **'Privacy and your data'**
  String get msg_Privacy_and_your_data;

  /// No description provided for @msg_Information_we_use.
  ///
  /// In en, this message translates to:
  /// **'Information we use'**
  String get msg_Information_we_use;

  /// No description provided for @msg_FinanceBase_processes_information_you_provide_or_that_is_needed_to_serve_your_account_identity_and_contact_details_profile_and_KYC_documents_account_and_loan_records_savings_and_repayment_activity_support_conversations_notifications_and_limited_security_information_such_as_sign_in_history_and_device_or_network_details.
  ///
  /// In en, this message translates to:
  /// **'FinanceBase processes information you provide or that is needed to serve your account: identity and contact details, profile and KYC documents, account and loan records, savings and repayment activity, support conversations, notifications, and limited security information such as sign-in history and device or network details.'**
  String
  get msg_FinanceBase_processes_information_you_provide_or_that_is_needed_to_serve_your_account_identity_and_contact_details_profile_and_KYC_documents_account_and_loan_records_savings_and_repayment_activity_support_conversations_notifications_and_limited_security_information_such_as_sign_in_history_and_device_or_network_details;

  /// No description provided for @msg_Why_we_use_it.
  ///
  /// In en, this message translates to:
  /// **'Why we use it'**
  String get msg_Why_we_use_it;

  /// No description provided for @msg_We_use_this_information_to_verify_identity_provide_and_secure_mobile_access_administer_accounts_and_financial_services_meet_regulatory_and_record_keeping_duties_prevent_fraud_respond_to_support_requests_and_maintain_the_reliability_of_the_app.
  ///
  /// In en, this message translates to:
  /// **'We use this information to verify identity, provide and secure mobile access, administer accounts and financial services, meet regulatory and record-keeping duties, prevent fraud, respond to support requests, and maintain the reliability of the app.'**
  String
  get msg_We_use_this_information_to_verify_identity_provide_and_secure_mobile_access_administer_accounts_and_financial_services_meet_regulatory_and_record_keeping_duties_prevent_fraud_respond_to_support_requests_and_maintain_the_reliability_of_the_app;

  /// No description provided for @msg_Access_and_safeguards.
  ///
  /// In en, this message translates to:
  /// **'Access and safeguards'**
  String get msg_Access_and_safeguards;

  /// No description provided for @msg_Information_is_available_to_authorized_FinanceBase_personnel_who_need_it_for_their_work_and_to_service_providers_used_to_operate_the_service_Access_controls_secure_connections_and_protected_storage_are_used_where_supported_by_the_service_Do_not_send_passwords_one_time_codes_or_payment_credentials_in_support_messages.
  ///
  /// In en, this message translates to:
  /// **'Information is available to authorized FinanceBase personnel who need it for their work and to service providers used to operate the service. Access controls, secure connections and protected storage are used where supported by the service. Do not send passwords, one-time codes or payment credentials in support messages.'**
  String
  get msg_Information_is_available_to_authorized_FinanceBase_personnel_who_need_it_for_their_work_and_to_service_providers_used_to_operate_the_service_Access_controls_secure_connections_and_protected_storage_are_used_where_supported_by_the_service_Do_not_send_passwords_one_time_codes_or_payment_credentials_in_support_messages;

  /// No description provided for @msg_Retention.
  ///
  /// In en, this message translates to:
  /// **'Retention'**
  String get msg_Retention;

  /// No description provided for @msg_Records_are_kept_only_as_needed_for_service_security_dispute_handling_and_applicable_financial_legal_or_regulatory_obligations_Financial_identity_fraud_prevention_and_audit_records_may_need_to_be_retained_even_when_an_account_is_no_longer_active.
  ///
  /// In en, this message translates to:
  /// **'Records are kept only as needed for service, security, dispute handling and applicable financial, legal or regulatory obligations. Financial, identity, fraud-prevention and audit records may need to be retained even when an account is no longer active.'**
  String
  get msg_Records_are_kept_only_as_needed_for_service_security_dispute_handling_and_applicable_financial_legal_or_regulatory_obligations_Financial_identity_fraud_prevention_and_audit_records_may_need_to_be_retained_even_when_an_account_is_no_longer_active;

  /// No description provided for @msg_Your_choices.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get msg_Your_choices;

  /// No description provided for @msg_You_can_review_permitted_profile_information_in_the_app_and_contact_support_about_your_information_You_may_submit_a_data_deletion_request_below_FinanceBase_will_review_what_can_be_deleted_or_de_identified_and_what_must_remain_under_applicable_retention_requirements_submitting_a_request_does_not_guarantee_that_every_record_can_be_erased.
  ///
  /// In en, this message translates to:
  /// **'You can review permitted profile information in the app and contact support about your information. You may submit a data deletion request below. FinanceBase will review what can be deleted or de-identified and what must remain under applicable retention requirements; submitting a request does not guarantee that every record can be erased.'**
  String
  get msg_You_can_review_permitted_profile_information_in_the_app_and_contact_support_about_your_information_You_may_submit_a_data_deletion_request_below_FinanceBase_will_review_what_can_be_deleted_or_de_identified_and_what_must_remain_under_applicable_retention_requirements_submitting_a_request_does_not_guarantee_that_every_record_can_be_erased;

  /// No description provided for @msg_Data_deletion_request.
  ///
  /// In en, this message translates to:
  /// **'Data deletion request'**
  String get msg_Data_deletion_request;

  /// No description provided for @msg_Request_that_FinanceBase_review_whether_eligible_personal_data_can_be_deleted_or_de_identified_Financial_and_other_legally_required_records_may_be_retained.
  ///
  /// In en, this message translates to:
  /// **'Request that FinanceBase review whether eligible personal data can be deleted or de-identified. Financial and other legally required records may be retained.'**
  String
  get msg_Request_that_FinanceBase_review_whether_eligible_personal_data_can_be_deleted_or_de_identified_Financial_and_other_legally_required_records_may_be_retained;

  /// No description provided for @msg_Request_service_is_not_available_right_now.
  ///
  /// In en, this message translates to:
  /// **'Request service is not available right now.'**
  String get msg_Request_service_is_not_available_right_now;

  /// No description provided for @msg_Request_status.
  ///
  /// In en, this message translates to:
  /// **'Request status'**
  String get msg_Request_status;

  /// No description provided for @msg_Request_data_deletion.
  ///
  /// In en, this message translates to:
  /// **'Request data deletion'**
  String get msg_Request_data_deletion;

  /// No description provided for @msg_This_in_app_notice_describes_the_customer_app_data_practices_Contact_support_for_questions_about_a_specific_record_or_request.
  ///
  /// In en, this message translates to:
  /// **'This in-app notice describes the customer app data practices. Contact support for questions about a specific record or request.'**
  String
  get msg_This_in_app_notice_describes_the_customer_app_data_practices_Contact_support_for_questions_about_a_specific_record_or_request;

  /// No description provided for @msg_Request_your_data_deletion.
  ///
  /// In en, this message translates to:
  /// **'Request your data deletion'**
  String get msg_Request_your_data_deletion;

  /// No description provided for @msg_Your_request_will_be_reviewed_by_FinanceBase_This_does_not_immediately_close_your_account_or_remove_records_that_must_be_retained_for_financial_legal_fraud_prevention_or_audit_purposes.
  ///
  /// In en, this message translates to:
  /// **'Your request will be reviewed by FinanceBase. This does not immediately close your account or remove records that must be retained for financial, legal, fraud-prevention or audit purposes.'**
  String
  get msg_Your_request_will_be_reviewed_by_FinanceBase_This_does_not_immediately_close_your_account_or_remove_records_that_must_be_retained_for_financial_legal_fraud_prevention_or_audit_purposes;

  /// No description provided for @msg_Submit_request.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get msg_Submit_request;

  /// No description provided for @msg_Your_request_was_submitted_for_review.
  ///
  /// In en, this message translates to:
  /// **'Your request was submitted for review.'**
  String get msg_Your_request_was_submitted_for_review;

  /// No description provided for @msg_Unable_to_load_your_request_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your request. Please try again.'**
  String get msg_Unable_to_load_your_request_Please_try_again;

  /// No description provided for @msg_Unable_to_submit_your_request_Please_try_again.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit your request. Please try again.'**
  String get msg_Unable_to_submit_your_request_Please_try_again;

  /// No description provided for @msg_Pending_review.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get msg_Pending_review;

  /// No description provided for @msg_Some_records_must_be_retained.
  ///
  /// In en, this message translates to:
  /// **'Some records must be retained'**
  String get msg_Some_records_must_be_retained;

  /// No description provided for @msg_Request_not_approved.
  ///
  /// In en, this message translates to:
  /// **'Request not approved'**
  String get msg_Request_not_approved;

  /// No description provided for @msg_Loading_your_request.
  ///
  /// In en, this message translates to:
  /// **'Loading your request...'**
  String get msg_Loading_your_request;

  /// No description provided for @msg_Last_updated_December_1_2026.
  ///
  /// In en, this message translates to:
  /// **'Last updated: December 1, 2026'**
  String get msg_Last_updated_December_1_2026;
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
      <String>['en', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
