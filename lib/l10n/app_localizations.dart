import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
    Locale('es'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Bus Ticketing System'**
  String get appTitle;

  /// Welcome message on the home screen
  ///
  /// In en, this message translates to:
  /// **'Where are you going today?'**
  String get welcomeMessage;

  /// No description provided for @searchBuses.
  ///
  /// In en, this message translates to:
  /// **'Search Buses'**
  String get searchBuses;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @myTickets.
  ///
  /// In en, this message translates to:
  /// **'My Tickets'**
  String get myTickets;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @popularRoutes.
  ///
  /// In en, this message translates to:
  /// **'Popular Routes'**
  String get popularRoutes;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @startingFrom.
  ///
  /// In en, this message translates to:
  /// **'Starting from {price}'**
  String startingFrom(String price);

  /// No description provided for @advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get advancedFilters;

  /// No description provided for @busType.
  ///
  /// In en, this message translates to:
  /// **'Bus Type'**
  String get busType;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price Range'**
  String get priceRange;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @sleeper.
  ///
  /// In en, this message translates to:
  /// **'Sleeper'**
  String get sleeper;

  /// No description provided for @ac.
  ///
  /// In en, this message translates to:
  /// **'AC'**
  String get ac;

  /// No description provided for @nonAc.
  ///
  /// In en, this message translates to:
  /// **'Non-AC'**
  String get nonAc;

  /// No description provided for @luxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get luxury;

  /// No description provided for @selectSourceDest.
  ///
  /// In en, this message translates to:
  /// **'Please select source and destination'**
  String get selectSourceDest;

  /// No description provided for @foundNearestStop.
  ///
  /// In en, this message translates to:
  /// **'Found nearest stop: {stopName}'**
  String foundNearestStop(String stopName);

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get listening;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionsDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are denied'**
  String get locationPermissionsDenied;

  /// No description provided for @locationPermissionsPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied.'**
  String get locationPermissionsPermanentlyDenied;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your journey'**
  String get signInToContinue;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Username or Email'**
  String get usernameOrEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'LOGIN'**
  String get login;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @loginWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Login with Biometrics'**
  String get loginWithBiometrics;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login Successful!'**
  String get loginSuccessful;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login Failed. Please check your credentials.'**
  String get loginFailed;

  /// No description provided for @enterBothCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please enter both username and password'**
  String get enterBothCredentials;

  /// No description provided for @serverWakingUp.
  ///
  /// In en, this message translates to:
  /// **'Server is waking up from sleep. This may take up to a minute...'**
  String get serverWakingUp;

  /// No description provided for @serverTakingTooLong.
  ///
  /// In en, this message translates to:
  /// **'Server is taking too long to respond. It might still be waking up. Please try again in 30 seconds.'**
  String get serverTakingTooLong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retry;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @joinUsBetterJourney.
  ///
  /// In en, this message translates to:
  /// **'Join us for a better journey'**
  String get joinUsBetterJourney;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields'**
  String get fillAllFields;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match!'**
  String get passwordsDoNotMatch;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Registration Successful! Please log in.'**
  String get registrationSuccessful;

  /// No description provided for @startingRegistration.
  ///
  /// In en, this message translates to:
  /// **'Starting registration. Connecting to server...'**
  String get startingRegistration;

  /// No description provided for @stillWaitingForServer.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for the server. It is taking longer than usual, please stay on this screen...'**
  String get stillWaitingForServer;

  /// No description provided for @almostThereServerReady.
  ///
  /// In en, this message translates to:
  /// **'Almost there! The server is nearly ready. Thank you for your patience.'**
  String get almostThereServerReady;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @estimatedArrival.
  ///
  /// In en, this message translates to:
  /// **'Estimated Arrival'**
  String get estimatedArrival;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @busInRoute.
  ///
  /// In en, this message translates to:
  /// **'Bus is currently in {location}'**
  String busInRoute(String location);

  /// No description provided for @viewStops.
  ///
  /// In en, this message translates to:
  /// **'View Stops'**
  String get viewStops;

  /// No description provided for @liveLocationCopied.
  ///
  /// In en, this message translates to:
  /// **'Live location link copied to clipboard! Share it with family.'**
  String get liveLocationCopied;

  /// No description provided for @emergencySos.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get emergencySos;

  /// No description provided for @sosConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This will send your live location and bus details to emergency services and your registered emergency contacts. Do you want to proceed?'**
  String get sosConfirmation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancel;

  /// No description provided for @triggerSos.
  ///
  /// In en, this message translates to:
  /// **'TRIGGER SOS'**
  String get triggerSos;

  /// No description provided for @sosAlertActive.
  ///
  /// In en, this message translates to:
  /// **'SOS Alert Active'**
  String get sosAlertActive;

  /// No description provided for @sosHelpOnWay.
  ///
  /// In en, this message translates to:
  /// **'Location shared with authorities and emergency contacts. Help is on the way.'**
  String get sosHelpOnWay;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss Alert'**
  String get dismiss;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @eTicketWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Ticket Wallet'**
  String get eTicketWallet;

  /// No description provided for @availableOffline.
  ///
  /// In en, this message translates to:
  /// **'Available offline for quick boarding'**
  String get availableOffline;

  /// No description provided for @cancelTicket.
  ///
  /// In en, this message translates to:
  /// **'Cancel Ticket'**
  String get cancelTicket;

  /// No description provided for @cancelConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this ticket? The refund will be credited to your AI Wallet.'**
  String get cancelConfirmation;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'YES, CANCEL'**
  String get yesCancel;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'NO'**
  String get no;

  /// No description provided for @cancellationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Cancellation submitted successfully.'**
  String get cancellationSubmitted;

  /// No description provided for @errorCancelling.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel booking. Please try again.'**
  String get errorCancelling;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @wallet_btn.
  ///
  /// In en, this message translates to:
  /// **'WALLET'**
  String get wallet_btn;

  /// No description provided for @cancel_btn.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancel_btn;

  /// No description provided for @trackingNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Tracking not available for this booking'**
  String get trackingNotAvailable;

  /// No description provided for @errorLoadingTracking.
  ///
  /// In en, this message translates to:
  /// **'Error loading tracking: {error}'**
  String errorLoadingTracking(String error);

  /// No description provided for @busNumber.
  ///
  /// In en, this message translates to:
  /// **'Bus Number'**
  String get busNumber;

  /// No description provided for @route.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'DOWNLOAD PDF'**
  String get downloadPdf;

  /// No description provided for @downloadingTicket.
  ///
  /// In en, this message translates to:
  /// **'Downloading E-Ticket for {busNumber}...'**
  String downloadingTicket(String busNumber);

  /// No description provided for @ticketSaved.
  ///
  /// In en, this message translates to:
  /// **'E-Ticket saved to downloads!'**
  String get ticketSaved;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'CONFIRMED'**
  String get confirmed;

  /// No description provided for @boardingPass.
  ///
  /// In en, this message translates to:
  /// **'Boarding Pass'**
  String get boardingPass;

  /// No description provided for @tapToEnlarge.
  ///
  /// In en, this message translates to:
  /// **'Tap to enlarge QR'**
  String get tapToEnlarge;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'CLOSE'**
  String get close;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'Travel AI'**
  String get aiAssistant;

  /// No description provided for @aiOnline.
  ///
  /// In en, this message translates to:
  /// **'Always Online'**
  String get aiOnline;

  /// No description provided for @aiGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am your AI Travel Assistant. How can I help you with your journey today?'**
  String get aiGreeting;

  /// No description provided for @askAnything.
  ///
  /// In en, this message translates to:
  /// **'Ask anything...'**
  String get askAnything;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'AI is thinking'**
  String get aiThinking;

  /// No description provided for @checkBooking.
  ///
  /// In en, this message translates to:
  /// **'Check My Booking'**
  String get checkBooking;

  /// No description provided for @cancelTicketAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel Ticket'**
  String get cancelTicketAction;

  /// No description provided for @paymentRefund.
  ///
  /// In en, this message translates to:
  /// **'Payment Refund'**
  String get paymentRefund;

  /// No description provided for @busDelayStatus.
  ///
  /// In en, this message translates to:
  /// **'Bus Delay Status'**
  String get busDelayStatus;

  /// No description provided for @amenitiesInfo.
  ///
  /// In en, this message translates to:
  /// **'Amenities Info'**
  String get amenitiesInfo;

  /// No description provided for @stripePayment.
  ///
  /// In en, this message translates to:
  /// **'Stripe Payment'**
  String get stripePayment;

  /// No description provided for @payWithStripe.
  ///
  /// In en, this message translates to:
  /// **'Pay with Stripe'**
  String get payWithStripe;

  /// No description provided for @paymentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Payment Processing...'**
  String get paymentProcessing;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment Failed'**
  String get paymentFailed;

  /// No description provided for @paymentCanceled.
  ///
  /// In en, this message translates to:
  /// **'Payment Canceled'**
  String get paymentCanceled;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful'**
  String get paymentSuccess;

  /// No description provided for @razorpayPayment.
  ///
  /// In en, this message translates to:
  /// **'Razorpay'**
  String get razorpayPayment;

  /// No description provided for @upiQrPayment.
  ///
  /// In en, this message translates to:
  /// **'UPI QR'**
  String get upiQrPayment;

  /// No description provided for @scanToPay.
  ///
  /// In en, this message translates to:
  /// **'Scan to pay securely'**
  String get scanToPay;

  /// No description provided for @upiAppsInfo.
  ///
  /// In en, this message translates to:
  /// **'Use any UPI app like GPay, PhonePe, or Paytm'**
  String get upiAppsInfo;

  /// No description provided for @iHavePaid.
  ///
  /// In en, this message translates to:
  /// **'I HAVE PAID'**
  String get iHavePaid;

  /// No description provided for @selectSeats.
  ///
  /// In en, this message translates to:
  /// **'SELECT SEATS'**
  String get selectSeats;

  /// No description provided for @pleaseLoginToBook.
  ///
  /// In en, this message translates to:
  /// **'Please login to book seats'**
  String get pleaseLoginToBook;

  /// No description provided for @seatAlreadyLocked.
  ///
  /// In en, this message translates to:
  /// **'Seat is already locked by another user'**
  String get seatAlreadyLocked;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @maxSeatsReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum 6 seats allowed'**
  String get maxSeatsReached;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session Expired'**
  String get sessionExpired;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your seat lock session has expired for security. Please restart.'**
  String get sessionExpiredMessage;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @continue_btn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_btn;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @promoApplied.
  ///
  /// In en, this message translates to:
  /// **'Promo code applied! 10% discount added.'**
  String get promoApplied;

  /// No description provided for @invalidPromo.
  ///
  /// In en, this message translates to:
  /// **'Invalid promo code'**
  String get invalidPromo;

  /// No description provided for @availableOffers.
  ///
  /// In en, this message translates to:
  /// **'Available Offers'**
  String get availableOffers;

  /// No description provided for @flat10Off.
  ///
  /// In en, this message translates to:
  /// **'Flat 10% OFF'**
  String get flat10Off;

  /// No description provided for @maxDiscount200.
  ///
  /// In en, this message translates to:
  /// **'Maximum discount up to ₹200'**
  String get maxDiscount200;

  /// No description provided for @firstTripSpecial.
  ///
  /// In en, this message translates to:
  /// **'First Trip Special'**
  String get firstTripSpecial;

  /// No description provided for @flat100Off.
  ///
  /// In en, this message translates to:
  /// **'Flat ₹100 OFF on your first booking'**
  String get flat100Off;

  /// No description provided for @fareBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Fare Breakdown'**
  String get fareBreakdown;

  /// No description provided for @baseFare.
  ///
  /// In en, this message translates to:
  /// **'Base Fare ({count} Seats)'**
  String baseFare(int count);

  /// No description provided for @bookingDiscount.
  ///
  /// In en, this message translates to:
  /// **'Booking Discount'**
  String get bookingDiscount;

  /// No description provided for @promoDiscount.
  ///
  /// In en, this message translates to:
  /// **'Promo Discount'**
  String get promoDiscount;

  /// No description provided for @convenienceFee.
  ///
  /// In en, this message translates to:
  /// **'Convenience Fee'**
  String get convenienceFee;

  /// No description provided for @totalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total Payable'**
  String get totalPayable;

  /// No description provided for @pleaseLoginFirst.
  ///
  /// In en, this message translates to:
  /// **'Please login first'**
  String get pleaseLoginFirst;

  /// No description provided for @failedToCreateBooking.
  ///
  /// In en, this message translates to:
  /// **'Failed to create booking: {error}'**
  String failedToCreateBooking(String error);

  /// No description provided for @safetyFeatures.
  ///
  /// In en, this message translates to:
  /// **'Safety Features'**
  String get safetyFeatures;

  /// No description provided for @womenSafetyMode.
  ///
  /// In en, this message translates to:
  /// **'Women Safety Mode'**
  String get womenSafetyMode;

  /// No description provided for @womenSafetyDesc.
  ///
  /// In en, this message translates to:
  /// **'Prioritize buses with higher safety ratings and female-only seating.'**
  String get womenSafetyDesc;

  /// No description provided for @emergencyContactNumber.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact Number'**
  String get emergencyContactNumber;

  /// No description provided for @requiredForSafetyMode.
  ///
  /// In en, this message translates to:
  /// **'Required for Safety Mode'**
  String get requiredForSafetyMode;

  /// No description provided for @savingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Great! You are saving ₹{amount} on this booking'**
  String savingsMessage(String amount);

  /// No description provided for @inclusivePromoDiscount.
  ///
  /// In en, this message translates to:
  /// **'Inclusive of ₹{amount} promo discount'**
  String inclusivePromoDiscount(String amount);

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @ticketsUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'For tickets and trip updates'**
  String get ticketsUpdatesDesc;

  /// No description provided for @safe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get safe;

  /// No description provided for @emailId.
  ///
  /// In en, this message translates to:
  /// **'Email ID'**
  String get emailId;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @enterValidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get enterValidPhone;

  /// No description provided for @passengerDetails.
  ///
  /// In en, this message translates to:
  /// **'Passenger Details'**
  String get passengerDetails;

  /// No description provided for @passengerIndex.
  ///
  /// In en, this message translates to:
  /// **'Passenger {index}'**
  String passengerIndex(int index);

  /// No description provided for @seatIndex.
  ///
  /// In en, this message translates to:
  /// **'Seat {index}'**
  String seatIndex(int index);

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterName;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @enterAge.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get enterAge;

  /// No description provided for @safetySecurity.
  ///
  /// In en, this message translates to:
  /// **'Safety & Security'**
  String get safetySecurity;

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo Code'**
  String get promoCode;

  /// No description provided for @enterPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Promo Code'**
  String get enterPromoCode;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'APPLIED'**
  String get applied;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'APPLY'**
  String get apply;

  /// No description provided for @viewAvailableOffers.
  ///
  /// In en, this message translates to:
  /// **'View available offers'**
  String get viewAvailableOffers;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Discount (10%)'**
  String get discountPercent;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'PAY NOW'**
  String get payNow;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error. The payment server might be waking up. Please try again.'**
  String get connectionError;

  /// No description provided for @pleaseSelectPayment.
  ///
  /// In en, this message translates to:
  /// **'Please select a payment method.'**
  String get pleaseSelectPayment;

  /// No description provided for @paymentSuccessCashback.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful! Cashback credited to AI Wallet.'**
  String get paymentSuccessCashback;

  /// No description provided for @completePayment.
  ///
  /// In en, this message translates to:
  /// **'Complete Payment'**
  String get completePayment;

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'TOTAL AMOUNT'**
  String get totalAmountLabel;

  /// No description provided for @bookingIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Booking ID'**
  String get bookingIdLabel;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @preparingSecurePayment.
  ///
  /// In en, this message translates to:
  /// **'Preparing secure payment...'**
  String get preparingSecurePayment;

  /// No description provided for @reviewsForBus.
  ///
  /// In en, this message translates to:
  /// **'Reviews for {busNumber}'**
  String reviewsForBus(String busNumber);

  /// No description provided for @ratingSummary.
  ///
  /// In en, this message translates to:
  /// **'{rating} / 5.0 ({count} ratings)'**
  String ratingSummary(double rating, int count);

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsCount(int count);

  /// No description provided for @cheapest.
  ///
  /// In en, this message translates to:
  /// **'CHEAPEST'**
  String get cheapest;

  /// No description provided for @bestRated.
  ///
  /// In en, this message translates to:
  /// **'BEST RATED'**
  String get bestRated;

  /// No description provided for @earliest.
  ///
  /// In en, this message translates to:
  /// **'EARLIEST'**
  String get earliest;

  /// No description provided for @saveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save ₹{amount}'**
  String saveAmount(String amount);

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From '**
  String get fromLabel;

  /// No description provided for @seatsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} Seats'**
  String seatsAvailable(int count);

  /// No description provided for @flashOffer.
  ///
  /// In en, this message translates to:
  /// **'Flash Offer: ₹{amount} off per seat!'**
  String flashOffer(int amount);

  /// No description provided for @brandNewBus.
  ///
  /// In en, this message translates to:
  /// **'Brand New Bus'**
  String get brandNewBus;

  /// No description provided for @busSafetyCheck.
  ///
  /// In en, this message translates to:
  /// **'Bus Safety Check'**
  String get busSafetyCheck;

  /// No description provided for @aiPriceAnalysis.
  ///
  /// In en, this message translates to:
  /// **'AI Price Analysis'**
  String get aiPriceAnalysis;

  /// No description provided for @pricePrediction.
  ///
  /// In en, this message translates to:
  /// **'Our AI predicts prices will rise by {percent}% in the next {hours} hours due to high demand.'**
  String pricePrediction(int percent, int hours);

  /// No description provided for @bestTimeToBook.
  ///
  /// In en, this message translates to:
  /// **'Best time to book! Prices are currently lower than average.'**
  String get bestTimeToBook;

  /// No description provided for @voiceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Try saying \"AC buses to Hyderabad\"'**
  String get voiceSearchHint;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @priceSort.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceSort;

  /// No description provided for @ratingSort.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingSort;

  /// No description provided for @timeSort.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeSort;

  /// No description provided for @boardingPoints.
  ///
  /// In en, this message translates to:
  /// **'Boarding Points'**
  String get boardingPoints;

  /// No description provided for @droppingPoints.
  ///
  /// In en, this message translates to:
  /// **'Dropping Points'**
  String get droppingPoints;

  /// No description provided for @operators.
  ///
  /// In en, this message translates to:
  /// **'Operators'**
  String get operators;

  /// No description provided for @anywhere.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get anywhere;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @feedbackSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your feedback matters.'**
  String get feedbackSuccess;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'WRITE A REVIEW'**
  String get writeReview;

  /// No description provided for @offers_label.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers_label;

  /// No description provided for @sortFilters.
  ///
  /// In en, this message translates to:
  /// **'Sort & Filters'**
  String get sortFilters;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search bus, type or amenities...'**
  String get searchHint;

  /// No description provided for @newBuses.
  ///
  /// In en, this message translates to:
  /// **'New Buses'**
  String get newBuses;

  /// No description provided for @abhiAssured.
  ///
  /// In en, this message translates to:
  /// **'Abhi Assured'**
  String get abhiAssured;

  /// No description provided for @busDescription.
  ///
  /// In en, this message translates to:
  /// **'VE AC Sleeper'**
  String get busDescription;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @seater.
  ///
  /// In en, this message translates to:
  /// **'Seater'**
  String get seater;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Oops! Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @noBusesFound.
  ///
  /// In en, this message translates to:
  /// **'No Buses Found'**
  String get noBusesFound;

  /// No description provided for @noBusesMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any buses for this route today. Try another route or date.'**
  String get noBusesMessage;

  /// No description provided for @groupDiscountApplied.
  ///
  /// In en, this message translates to:
  /// **'Group Discount Applied! You saved 10% on this booking.'**
  String get groupDiscountApplied;

  /// No description provided for @addMoreForDiscount.
  ///
  /// In en, this message translates to:
  /// **'Add 1 more seat to get a 10% Group Discount!'**
  String get addMoreForDiscount;

  /// No description provided for @seatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Seats: {seats}'**
  String seatsLabel(String seats);

  /// No description provided for @trackBus.
  ///
  /// In en, this message translates to:
  /// **'Track Bus'**
  String get trackBus;

  /// No description provided for @refreshSeats.
  ///
  /// In en, this message translates to:
  /// **'Refresh Seats'**
  String get refreshSeats;

  /// No description provided for @journeySummary.
  ///
  /// In en, this message translates to:
  /// **'{route} • {date}'**
  String journeySummary(Object date, Object route);

  /// No description provided for @seatsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Seat} other{{count} Seats}}'**
  String seatsCount(num count);

  /// No description provided for @eTicket.
  ///
  /// In en, this message translates to:
  /// **'E-Ticket'**
  String get eTicket;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'BACK TO HOME'**
  String get backToHome;

  /// No description provided for @originLabel.
  ///
  /// In en, this message translates to:
  /// **'ORIGIN'**
  String get originLabel;

  /// No description provided for @destinationLabel.
  ///
  /// In en, this message translates to:
  /// **'DESTINATION'**
  String get destinationLabel;

  /// No description provided for @destinationWeather.
  ///
  /// In en, this message translates to:
  /// **'Destination Weather'**
  String get destinationWeather;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get timeLabel;

  /// No description provided for @busNoLabel.
  ///
  /// In en, this message translates to:
  /// **'BUS NO'**
  String get busNoLabel;

  /// No description provided for @seatsHeader.
  ///
  /// In en, this message translates to:
  /// **'SEATS'**
  String get seatsHeader;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'PRICE'**
  String get priceLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'STATUS'**
  String get statusLabel;

  /// No description provided for @scanForBoarding.
  ///
  /// In en, this message translates to:
  /// **'SCAN FOR BOARDING'**
  String get scanForBoarding;

  /// No description provided for @safetyInstructionText.
  ///
  /// In en, this message translates to:
  /// **'Please reach the boarding point 15 minutes before the scheduled time. Carry a valid photo ID.'**
  String get safetyInstructionText;

  /// No description provided for @netBankingPayment.
  ///
  /// In en, this message translates to:
  /// **'Net Banking'**
  String get netBankingPayment;

  /// No description provided for @phonePePayment.
  ///
  /// In en, this message translates to:
  /// **'PhonePe'**
  String get phonePePayment;

  /// No description provided for @gPayPayment.
  ///
  /// In en, this message translates to:
  /// **'Google Pay'**
  String get gPayPayment;

  /// No description provided for @paytmPayment.
  ///
  /// In en, this message translates to:
  /// **'Paytm'**
  String get paytmPayment;

  /// No description provided for @weatherInCity.
  ///
  /// In en, this message translates to:
  /// **'{condition}, {temp}°C in {city}'**
  String weatherInCity(Object city, Object condition, Object temp);

  /// No description provided for @weatherBanner.
  ///
  /// In en, this message translates to:
  /// **'Current weather in {location}: {temp}°C, {condition}. {message}'**
  String weatherBanner(
    String location,
    double temp,
    String condition,
    String message,
  );

  /// No description provided for @rainyMessage.
  ///
  /// In en, this message translates to:
  /// **'Expect travel delays.'**
  String get rainyMessage;

  /// No description provided for @sunnyMessage.
  ///
  /// In en, this message translates to:
  /// **'Perfect for travel!'**
  String get sunnyMessage;

  /// No description provided for @bookATicket.
  ///
  /// In en, this message translates to:
  /// **'Book a Ticket'**
  String get bookATicket;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get origin;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @passengers.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get passengers;

  /// No description provided for @failedToLoadStops.
  ///
  /// In en, this message translates to:
  /// **'Failed to load bus stops: {error}'**
  String failedToLoadStops(Object error);

  /// No description provided for @pleaseFillDetails.
  ///
  /// In en, this message translates to:
  /// **'Please fill all booking details.'**
  String get pleaseFillDetails;

  /// No description provided for @busTicketing.
  ///
  /// In en, this message translates to:
  /// **'BUS TICKETING'**
  String get busTicketing;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @tracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tracker;

  /// No description provided for @parcels.
  ///
  /// In en, this message translates to:
  /// **'Parcels'**
  String get parcels;

  /// No description provided for @liveMap.
  ///
  /// In en, this message translates to:
  /// **'Live Map'**
  String get liveMap;

  /// No description provided for @safety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get safety;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @aiTravelInsight.
  ///
  /// In en, this message translates to:
  /// **'AI Travel Insight'**
  String get aiTravelInsight;

  /// No description provided for @jioLocator.
  ///
  /// In en, this message translates to:
  /// **'Jio Locator'**
  String get jioLocator;

  /// No description provided for @aiTipDefault.
  ///
  /// In en, this message translates to:
  /// **'Buses on common routes are usually 15% cheaper if booked before 9 AM. Traffic is expected to be light today.'**
  String get aiTipDefault;

  /// No description provided for @aiRecommendationDefault.
  ///
  /// In en, this message translates to:
  /// **'Recommended: Morning AC Buses'**
  String get aiRecommendationDefault;

  /// No description provided for @aiTipRainy.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain expected. Traffic is {traffic}. Expect delays on Mumbai-Pune route.'**
  String aiTipRainy(Object traffic);

  /// No description provided for @aiRecommendationRainy.
  ///
  /// In en, this message translates to:
  /// **'Safety Tip: Prefer Volvo/Sleeper'**
  String get aiRecommendationRainy;

  /// No description provided for @aiTipHeavyTraffic.
  ///
  /// In en, this message translates to:
  /// **'Heavy traffic alert! {event}. We recommend booking a bus with a later departure or an earlier one.'**
  String aiTipHeavyTraffic(Object event);

  /// No description provided for @aiRecommendationHeavyTraffic.
  ///
  /// In en, this message translates to:
  /// **'Travel Alert: Expect 30m delay'**
  String get aiRecommendationHeavyTraffic;

  /// No description provided for @aiTipHot.
  ///
  /// In en, this message translates to:
  /// **'High temperature alert ({temp}°C). Traffic is {traffic}. We recommend AC buses for a comfortable journey.'**
  String aiTipHot(Object temp, Object traffic);

  /// No description provided for @aiRecommendationHot.
  ///
  /// In en, this message translates to:
  /// **'Booking Tip: 40% AC seats left'**
  String get aiRecommendationHot;

  /// No description provided for @aiTipPerfect.
  ///
  /// In en, this message translates to:
  /// **'It\'s {temp}°C and {condition} in {city}. Traffic is {traffic}. {eventMessage}'**
  String aiTipPerfect(
    Object city,
    Object condition,
    Object eventMessage,
    Object temp,
    Object traffic,
  );

  /// No description provided for @aiRecommendationPerfect.
  ///
  /// In en, this message translates to:
  /// **'Travel Insight: Ideal conditions'**
  String get aiRecommendationPerfect;

  /// No description provided for @userNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'User not logged in'**
  String get userNotLoggedIn;

  /// No description provided for @rebooking.
  ///
  /// In en, this message translates to:
  /// **'Rebooking for {route}...'**
  String rebooking(Object route);

  /// No description provided for @rateJourney.
  ///
  /// In en, this message translates to:
  /// **'Rate your journey'**
  String get rateJourney;

  /// No description provided for @tripFeedback.
  ///
  /// In en, this message translates to:
  /// **'How was your trip with {busNumber}?'**
  String tripFeedback(Object busNumber);

  /// No description provided for @shareFeedback.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback (optional)'**
  String get shareFeedback;

  /// No description provided for @thankYouFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get thankYouFeedback;

  /// No description provided for @rebook.
  ///
  /// In en, this message translates to:
  /// **'REBOOK'**
  String get rebook;

  /// No description provided for @rateTrip.
  ///
  /// In en, this message translates to:
  /// **'RATE TRIP'**
  String get rateTrip;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings found'**
  String get noBookings;

  /// No description provided for @startJourneyToday.
  ///
  /// In en, this message translates to:
  /// **'Start your journey today!'**
  String get startJourneyToday;

  /// No description provided for @aiWallet.
  ///
  /// In en, this message translates to:
  /// **'AI Wallet'**
  String get aiWallet;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @travelSavingsGoal.
  ///
  /// In en, this message translates to:
  /// **'Travel Savings Goal'**
  String get travelSavingsGoal;

  /// No description provided for @nextTrip.
  ///
  /// In en, this message translates to:
  /// **'Next Trip: {city}'**
  String nextTrip(Object city);

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'saved'**
  String get saved;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @debit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get debit;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get reward;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get currentBalance;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @cashback.
  ///
  /// In en, this message translates to:
  /// **'Cashback'**
  String get cashback;

  /// No description provided for @addMoney.
  ///
  /// In en, this message translates to:
  /// **'Add Money'**
  String get addMoney;

  /// No description provided for @scanAndPay.
  ///
  /// In en, this message translates to:
  /// **'Scan & Pay'**
  String get scanAndPay;

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @noFilterTransactions.
  ///
  /// In en, this message translates to:
  /// **'No {filter} transactions'**
  String noFilterTransactions(Object filter);

  /// No description provided for @busTracker.
  ///
  /// In en, this message translates to:
  /// **'Bus Tracker'**
  String get busTracker;

  /// No description provided for @enterBusNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Bus Number (e.g. AP01-1234)'**
  String get enterBusNumber;

  /// No description provided for @busLabel.
  ///
  /// In en, this message translates to:
  /// **'Bus: {number}'**
  String busLabel(Object number);

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String typeLabel(Object type);

  /// No description provided for @recentBookings.
  ///
  /// In en, this message translates to:
  /// **'Your Recent Bookings'**
  String get recentBookings;

  /// No description provided for @noActiveBookings.
  ///
  /// In en, this message translates to:
  /// **'No active bookings to track.'**
  String get noActiveBookings;

  /// No description provided for @dateLabelWithParam.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String dateLabelWithParam(String date);

  /// No description provided for @errorLoadBus.
  ///
  /// In en, this message translates to:
  /// **'Could not load bus details: {error}'**
  String errorLoadBus(Object error);

  /// No description provided for @aiResponseBooking.
  ///
  /// In en, this message translates to:
  /// **'I can see your latest booking for {busNumber}. Would you like to view the E-Ticket or track the bus location?'**
  String aiResponseBooking(Object busNumber);

  /// No description provided for @aiResponseCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancellation is easy! Just go to \'My Bookings\', select your trip, and click \'Cancel\'. Refunds are processed instantly to your AI Wallet.'**
  String get aiResponseCancel;

  /// No description provided for @aiResponseRefund.
  ///
  /// In en, this message translates to:
  /// **'Payments are secured via Razorpay/Stripe. If a transaction fails, refunds are initiated within 24 hours. Check your \'Wallet\' for status.'**
  String get aiResponseRefund;

  /// No description provided for @aiResponseDelay.
  ///
  /// In en, this message translates to:
  /// **'Our AI predicts a {delay} delay for the {route} route due to traffic. You can track the real-time location using the \'Track\' button.'**
  String aiResponseDelay(Object delay, Object route);

  /// No description provided for @aiResponseAmenities.
  ///
  /// In en, this message translates to:
  /// **'Most of our Premium buses offer Free Wi-Fi, AC, charging ports, and water bottles. Look for the icons in the bus listing!'**
  String get aiResponseAmenities;

  /// No description provided for @aiResponseDefault.
  ///
  /// In en, this message translates to:
  /// **'That\'s an interesting question! I\'m still learning, but I can help you book tickets, track buses, or manage your wallet. What would you like to do next?'**
  String get aiResponseDefault;

  /// No description provided for @safetyPriority.
  ///
  /// In en, this message translates to:
  /// **'Your safety is our priority'**
  String get safetyPriority;

  /// No description provided for @safetySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your emergency contacts and safety preferences.'**
  String get safetySubtitle;

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact'**
  String get emergencyContact;

  /// No description provided for @emergencyDesc.
  ///
  /// In en, this message translates to:
  /// **'This contact will be notified in case of an emergency during your trip.'**
  String get emergencyDesc;

  /// No description provided for @addPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Add phone number'**
  String get addPhoneNumber;

  /// No description provided for @updateContact.
  ///
  /// In en, this message translates to:
  /// **'Update Contact'**
  String get updateContact;

  /// No description provided for @activeFeatures.
  ///
  /// In en, this message translates to:
  /// **'Active Features'**
  String get activeFeatures;

  /// No description provided for @shareLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Share Live Location'**
  String get shareLiveLocation;

  /// No description provided for @shareLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically share your trip progress with emergency contacts.'**
  String get shareLocationDesc;

  /// No description provided for @highTemp.
  ///
  /// In en, this message translates to:
  /// **'H'**
  String get highTemp;

  /// No description provided for @lowTemp.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get lowTemp;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @arrivalAlerts.
  ///
  /// In en, this message translates to:
  /// **'Arrival Alerts'**
  String get arrivalAlerts;

  /// No description provided for @arrivalAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Get notified 500m before your destination.'**
  String get arrivalAlertsDesc;

  /// No description provided for @safetyTip.
  ///
  /// In en, this message translates to:
  /// **'Keep your GPS on during the trip to enable \"Share Location\" and \"Arrival Alerts\".'**
  String get safetyTip;

  /// No description provided for @exclusiveOffers.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Offers'**
  String get exclusiveOffers;

  /// No description provided for @moreDeals.
  ///
  /// In en, this message translates to:
  /// **'More Deals for You'**
  String get moreDeals;

  /// No description provided for @megaDeal.
  ///
  /// In en, this message translates to:
  /// **'MEGA DEAL'**
  String get megaDeal;

  /// No description provided for @cashbackHero.
  ///
  /// In en, this message translates to:
  /// **'Get up to ₹200 Cashback'**
  String get cashbackHero;

  /// No description provided for @cashbackDesc.
  ///
  /// In en, this message translates to:
  /// **'On all bookings above ₹500 using AI-Wallet.'**
  String get cashbackDesc;

  /// No description provided for @claimNow.
  ///
  /// In en, this message translates to:
  /// **'Claim Now'**
  String get claimNow;

  /// No description provided for @firstBookingOffer.
  ///
  /// In en, this message translates to:
  /// **'50% OFF on your first booking'**
  String get firstBookingOffer;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String validUntil(Object date);

  /// No description provided for @weekendOffer.
  ///
  /// In en, this message translates to:
  /// **'Flat 20% OFF on weekend trips'**
  String get weekendOffer;

  /// No description provided for @validWeekend.
  ///
  /// In en, this message translates to:
  /// **'Valid for Sat & Sun bookings'**
  String get validWeekend;

  /// No description provided for @studentOffer.
  ///
  /// In en, this message translates to:
  /// **'30% OFF for Students'**
  String get studentOffer;

  /// No description provided for @studentOfferDesc.
  ///
  /// In en, this message translates to:
  /// **'Requires valid student ID verification'**
  String get studentOfferDesc;

  /// No description provided for @goPremium.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get goPremium;

  /// No description provided for @premiumDesc.
  ///
  /// In en, this message translates to:
  /// **'Get 0% service fee and priority support.'**
  String get premiumDesc;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @parcelService.
  ///
  /// In en, this message translates to:
  /// **'Parcel Service'**
  String get parcelService;

  /// No description provided for @bookParcel.
  ///
  /// In en, this message translates to:
  /// **'Book Parcel'**
  String get bookParcel;

  /// No description provided for @trackParcel.
  ///
  /// In en, this message translates to:
  /// **'Track Parcel'**
  String get trackParcel;

  /// No description provided for @parcelHistory.
  ///
  /// In en, this message translates to:
  /// **'Parcel History'**
  String get parcelHistory;

  /// No description provided for @senderDetails.
  ///
  /// In en, this message translates to:
  /// **'Sender Details'**
  String get senderDetails;

  /// No description provided for @senderName.
  ///
  /// In en, this message translates to:
  /// **'Sender Name'**
  String get senderName;

  /// No description provided for @senderPhone.
  ///
  /// In en, this message translates to:
  /// **'Sender Phone'**
  String get senderPhone;

  /// No description provided for @receiverDetails.
  ///
  /// In en, this message translates to:
  /// **'Receiver Details'**
  String get receiverDetails;

  /// No description provided for @receiverName.
  ///
  /// In en, this message translates to:
  /// **'Receiver Name'**
  String get receiverName;

  /// No description provided for @receiverPhone.
  ///
  /// In en, this message translates to:
  /// **'Receiver Phone'**
  String get receiverPhone;

  /// No description provided for @parcelDetails.
  ///
  /// In en, this message translates to:
  /// **'Parcel Details'**
  String get parcelDetails;

  /// No description provided for @originCity.
  ///
  /// In en, this message translates to:
  /// **'Origin City'**
  String get originCity;

  /// No description provided for @destinationCity.
  ///
  /// In en, this message translates to:
  /// **'Destination City'**
  String get destinationCity;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKg;

  /// No description provided for @parcelType.
  ///
  /// In en, this message translates to:
  /// **'Parcel Type'**
  String get parcelType;

  /// No description provided for @bookParcelNow.
  ///
  /// In en, this message translates to:
  /// **'Book Parcel Now'**
  String get bookParcelNow;

  /// No description provided for @enterTrackingNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Tracking Number'**
  String get enterTrackingNumber;

  /// No description provided for @trackingHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. PRL1700000000'**
  String get trackingHint;

  /// No description provided for @trackingStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String trackingStatus(String status);

  /// No description provided for @enterTrackingToSeeStatus.
  ///
  /// In en, this message translates to:
  /// **'Enter a tracking number to see parcel status'**
  String get enterTrackingToSeeStatus;

  /// No description provided for @bookingSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Booking Successful'**
  String get bookingSuccessful;

  /// No description provided for @trackingNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Tracking Number: {number}'**
  String trackingNumberLabel(String number);

  /// No description provided for @totalPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Price: ₹{price}'**
  String totalPriceLabel(String price);

  /// No description provided for @trackingNote.
  ///
  /// In en, this message translates to:
  /// **'Please note your tracking number to track your parcel.'**
  String get trackingNote;

  /// No description provided for @trackNow.
  ///
  /// In en, this message translates to:
  /// **'Track Now'**
  String get trackNow;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @noParcelBookings.
  ///
  /// In en, this message translates to:
  /// **'No parcel bookings found.'**
  String get noParcelBookings;

  /// No description provided for @statusLabelWithParam.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusLabelWithParam(String status);

  /// No description provided for @priceLabelWithParam.
  ///
  /// In en, this message translates to:
  /// **'Price: ₹{price}'**
  String priceLabelWithParam(String price);

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @busArrivingDesc.
  ///
  /// In en, this message translates to:
  /// **'Bus {busNumber} is less than 500m away.'**
  String busArrivingDesc(String busNumber);

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeLabel;

  /// No description provided for @bookedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Booked On'**
  String get bookedOnLabel;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @senderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get senderLabel;

  /// No description provided for @receiverLabel.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiverLabel;

  /// No description provided for @typeLabelParcel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabelParcel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @electronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get electronics;

  /// No description provided for @fragile.
  ///
  /// In en, this message translates to:
  /// **'Fragile'**
  String get fragile;

  /// No description provided for @liveTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking: {busNumber}'**
  String liveTrackingTitle(String busNumber);

  /// No description provided for @calculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating...'**
  String get calculating;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @nextStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Stop: '**
  String get nextStopLabel;

  /// No description provided for @stopDriverMode.
  ///
  /// In en, this message translates to:
  /// **'Stop Driver Mode'**
  String get stopDriverMode;

  /// No description provided for @startDriverMode.
  ///
  /// In en, this message translates to:
  /// **'Start Driver Mode'**
  String get startDriverMode;

  /// No description provided for @driverModeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Driver Mode Enabled: Sending GPS updates'**
  String get driverModeEnabled;

  /// No description provided for @driverModeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Driver Mode Disabled'**
  String get driverModeDisabled;

  /// No description provided for @busArrivingSoon.
  ///
  /// In en, this message translates to:
  /// **'Bus Arriving Soon!'**
  String get busArrivingSoon;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @premiumMember.
  ///
  /// In en, this message translates to:
  /// **'Premium Member'**
  String get premiumMember;

  /// No description provided for @ticketsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get ticketsLabel;

  /// No description provided for @pointsLabel.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get pointsLabel;

  /// No description provided for @refundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refundsLabel;

  /// No description provided for @referEarn.
  ///
  /// In en, this message translates to:
  /// **'Refer & Earn ₹{amount}'**
  String referEarn(String amount);

  /// No description provided for @referDesc.
  ///
  /// In en, this message translates to:
  /// **'Invite friends and get rewards on their first booking!'**
  String get referDesc;

  /// No description provided for @referralCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Referral code copied!'**
  String get referralCodeCopied;

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'COPY'**
  String get copyLabel;

  /// No description provided for @savedPayments.
  ///
  /// In en, this message translates to:
  /// **'Saved Payments'**
  String get savedPayments;

  /// No description provided for @savedPaymentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage your cards and UPI IDs'**
  String get savedPaymentsDesc;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Trip updates and offers'**
  String get notificationsDesc;

  /// No description provided for @biometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get biometricLogin;

  /// No description provided for @biometricDesc.
  ///
  /// In en, this message translates to:
  /// **'Secure login using your fingerprint/face'**
  String get biometricDesc;

  /// No description provided for @biometricsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics not available on this device'**
  String get biometricsNotAvailable;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @helpSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'FAQs and customer care'**
  String get helpSupportDesc;

  /// No description provided for @logoutLabel.
  ///
  /// In en, this message translates to:
  /// **'LOGOUT'**
  String get logoutLabel;

  /// No description provided for @searchBusesHint.
  ///
  /// In en, this message translates to:
  /// **'Search buses or stops near you...'**
  String get searchBusesHint;

  /// No description provided for @busRouteMap.
  ///
  /// In en, this message translates to:
  /// **'Bus Route Map'**
  String get busRouteMap;

  /// No description provided for @noStopsFound.
  ///
  /// In en, this message translates to:
  /// **'No stops found for this bus'**
  String get noStopsFound;

  /// No description provided for @keywordBooking.
  ///
  /// In en, this message translates to:
  /// **'booking'**
  String get keywordBooking;

  /// No description provided for @keywordCancel.
  ///
  /// In en, this message translates to:
  /// **'cancel'**
  String get keywordCancel;

  /// No description provided for @keywordRefund.
  ///
  /// In en, this message translates to:
  /// **'refund'**
  String get keywordRefund;

  /// No description provided for @keywordPayment.
  ///
  /// In en, this message translates to:
  /// **'payment'**
  String get keywordPayment;

  /// No description provided for @keywordDelay.
  ///
  /// In en, this message translates to:
  /// **'delay'**
  String get keywordDelay;

  /// No description provided for @keywordStatus.
  ///
  /// In en, this message translates to:
  /// **'status'**
  String get keywordStatus;

  /// No description provided for @keywordAmenities.
  ///
  /// In en, this message translates to:
  /// **'amenities'**
  String get keywordAmenities;

  /// No description provided for @keywordWifi.
  ///
  /// In en, this message translates to:
  /// **'wifi'**
  String get keywordWifi;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
