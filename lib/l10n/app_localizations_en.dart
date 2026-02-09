// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bus Ticketing System';

  @override
  String get welcomeMessage => 'Where are you going today?';

  @override
  String get searchBuses => 'Search Buses';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get date => 'Date';

  @override
  String get profile => 'Profile';

  @override
  String get wallet => 'Wallet';

  @override
  String get myTickets => 'My Tickets';

  @override
  String get settings => 'Settings';

  @override
  String get popularRoutes => 'Popular Routes';

  @override
  String get seeAll => 'See All';

  @override
  String startingFrom(String price) {
    return 'Starting from $price';
  }

  @override
  String get advancedFilters => 'Advanced Filters';

  @override
  String get busType => 'Bus Type';

  @override
  String get priceRange => 'Price Range';

  @override
  String get all => 'All';

  @override
  String get sleeper => 'Sleeper';

  @override
  String get ac => 'AC';

  @override
  String get nonAc => 'Non-AC';

  @override
  String get luxury => 'Luxury';

  @override
  String get selectSourceDest => 'Please select source and destination';

  @override
  String foundNearestStop(String stopName) {
    return 'Found nearest stop: $stopName';
  }

  @override
  String get listening => 'Listening...';

  @override
  String get locationServicesDisabled => 'Location services are disabled.';

  @override
  String get locationPermissionsDenied => 'Location permissions are denied';

  @override
  String get locationPermissionsPermanentlyDenied =>
      'Location permissions are permanently denied.';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInToContinue => 'Sign in to continue your journey';

  @override
  String get usernameOrEmail => 'Username or Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get login => 'LOGIN';

  @override
  String get or => 'OR';

  @override
  String get loginWithBiometrics => 'Login with Biometrics';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get signUp => 'Sign Up';

  @override
  String get loginSuccessful => 'Login Successful!';

  @override
  String get loginFailed => 'Login Failed. Please check your credentials.';

  @override
  String get enterBothCredentials => 'Please enter both username and password';

  @override
  String get serverWakingUp =>
      'Server is waking up from sleep. This may take up to a minute...';

  @override
  String get serverTakingTooLong =>
      'Server is taking too long to respond. It might still be waking up. Please try again in 30 seconds.';

  @override
  String get retry => 'RETRY';

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinUsBetterJourney => 'Join us for a better journey';

  @override
  String get fullName => 'Full Name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get fillAllFields => 'Please fill in all fields';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match!';

  @override
  String get registrationSuccessful =>
      'Registration Successful! Please log in.';

  @override
  String get startingRegistration =>
      'Starting registration. Connecting to server...';

  @override
  String get stillWaitingForServer =>
      'Still waiting for the server. It is taking longer than usual, please stay on this screen...';

  @override
  String get almostThereServerReady =>
      'Almost there! The server is nearly ready. Thank you for your patience.';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get signIn => 'Sign In';

  @override
  String get sos => 'SOS';

  @override
  String get estimatedArrival => 'Estimated Arrival';

  @override
  String get distance => 'Distance';

  @override
  String busInRoute(String location) {
    return 'Bus is currently in $location';
  }

  @override
  String get viewStops => 'View Stops';

  @override
  String get liveLocationCopied =>
      'Live location link copied to clipboard! Share it with family.';

  @override
  String get emergencySos => 'Emergency SOS';

  @override
  String get sosConfirmation =>
      'This will send your live location and bus details to emergency services and your registered emergency contacts. Do you want to proceed?';

  @override
  String get cancel => 'CANCEL';

  @override
  String get triggerSos => 'TRIGGER SOS';

  @override
  String get sosAlertActive => 'SOS Alert Active';

  @override
  String get sosHelpOnWay =>
      'Location shared with authorities and emergency contacts. Help is on the way.';

  @override
  String get dismiss => 'Dismiss Alert';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get eTicketWallet => 'E-Ticket Wallet';

  @override
  String get availableOffline => 'Available offline for quick boarding';

  @override
  String get cancelTicket => 'Cancel Ticket';

  @override
  String get cancelConfirmation =>
      'Are you sure you want to cancel this ticket? The refund will be credited to your AI Wallet.';

  @override
  String get yesCancel => 'YES, CANCEL';

  @override
  String get no => 'NO';

  @override
  String get cancellationSubmitted => 'Cancellation submitted successfully.';

  @override
  String get errorCancelling => 'Failed to cancel booking. Please try again.';

  @override
  String get track => 'Track';

  @override
  String get wallet_btn => 'WALLET';

  @override
  String get cancel_btn => 'CANCEL';

  @override
  String get trackingNotAvailable => 'Tracking not available for this booking';

  @override
  String errorLoadingTracking(String error) {
    return 'Error loading tracking: $error';
  }

  @override
  String get busNumber => 'Bus Number';

  @override
  String get route => 'Route';

  @override
  String get seats => 'Seats';

  @override
  String get status => 'Status';

  @override
  String get downloadPdf => 'DOWNLOAD PDF';

  @override
  String downloadingTicket(String busNumber) {
    return 'Downloading E-Ticket for $busNumber...';
  }

  @override
  String get ticketSaved => 'E-Ticket saved to downloads!';

  @override
  String get confirmed => 'CONFIRMED';

  @override
  String get boardingPass => 'Boarding Pass';

  @override
  String get tapToEnlarge => 'Tap to enlarge QR';

  @override
  String get close => 'CLOSE';

  @override
  String get aiAssistant => 'Travel AI';

  @override
  String get aiOnline => 'Always Online';

  @override
  String get aiGreeting =>
      'Hello! I am your AI Travel Assistant. How can I help you with your journey today?';

  @override
  String get askAnything => 'Ask anything...';

  @override
  String get aiThinking => 'AI is thinking';

  @override
  String get checkBooking => 'Check My Booking';

  @override
  String get cancelTicketAction => 'Cancel Ticket';

  @override
  String get paymentRefund => 'Payment Refund';

  @override
  String get busDelayStatus => 'Bus Delay Status';

  @override
  String get amenitiesInfo => 'Amenities Info';

  @override
  String get stripePayment => 'Stripe Payment';

  @override
  String get payWithStripe => 'Pay with Stripe';

  @override
  String get paymentProcessing => 'Payment Processing...';

  @override
  String get paymentFailed => 'Payment Failed';

  @override
  String get paymentCanceled => 'Payment Canceled';

  @override
  String get paymentSuccess => 'Payment Successful';

  @override
  String get razorpayPayment => 'Razorpay';

  @override
  String get upiQrPayment => 'UPI QR';

  @override
  String get scanToPay => 'Scan to pay securely';

  @override
  String get upiAppsInfo => 'Use any UPI app like GPay, PhonePe, or Paytm';

  @override
  String get iHavePaid => 'I HAVE PAID';

  @override
  String get selectSeats => 'SELECT SEATS';

  @override
  String get pleaseLoginToBook => 'Please login to book seats';

  @override
  String get seatAlreadyLocked => 'Seat is already locked by another user';

  @override
  String get refresh => 'Refresh';

  @override
  String get maxSeatsReached => 'Maximum 6 seats allowed';

  @override
  String get sessionExpired => 'Session Expired';

  @override
  String get sessionExpiredMessage =>
      'Your seat lock session has expired for security. Please restart.';

  @override
  String get restart => 'Restart';

  @override
  String get continue_btn => 'Continue';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get promoApplied => 'Promo code applied! 10% discount added.';

  @override
  String get invalidPromo => 'Invalid promo code';

  @override
  String get availableOffers => 'Available Offers';

  @override
  String get flat10Off => 'Flat 10% OFF';

  @override
  String get maxDiscount200 => 'Maximum discount up to ₹200';

  @override
  String get firstTripSpecial => 'First Trip Special';

  @override
  String get flat100Off => 'Flat ₹100 OFF on your first booking';

  @override
  String get fareBreakdown => 'Fare Breakdown';

  @override
  String baseFare(int count) {
    return 'Base Fare ($count Seats)';
  }

  @override
  String get bookingDiscount => 'Booking Discount';

  @override
  String get promoDiscount => 'Promo Discount';

  @override
  String get convenienceFee => 'Convenience Fee';

  @override
  String get totalPayable => 'Total Payable';

  @override
  String get pleaseLoginFirst => 'Please login first';

  @override
  String failedToCreateBooking(String error) {
    return 'Failed to create booking: $error';
  }

  @override
  String get safetyFeatures => 'Safety Features';

  @override
  String get womenSafetyMode => 'Women Safety Mode';

  @override
  String get womenSafetyDesc =>
      'Prioritize buses with higher safety ratings and female-only seating.';

  @override
  String get emergencyContactNumber => 'Emergency Contact Number';

  @override
  String get requiredForSafetyMode => 'Required for Safety Mode';

  @override
  String savingsMessage(String amount) {
    return 'Great! You are saving ₹$amount on this booking';
  }

  @override
  String inclusivePromoDiscount(String amount) {
    return 'Inclusive of ₹$amount promo discount';
  }

  @override
  String get details => 'Details';

  @override
  String get contactInformation => 'Contact Information';

  @override
  String get ticketsUpdatesDesc => 'For tickets and trip updates';

  @override
  String get safe => 'Safe';

  @override
  String get emailId => 'Email ID';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get mobileNumber => 'Mobile Number';

  @override
  String get enterValidPhone => 'Enter a valid phone number';

  @override
  String get passengerDetails => 'Passenger Details';

  @override
  String passengerIndex(int index) {
    return 'Passenger $index';
  }

  @override
  String seatIndex(int index) {
    return 'Seat $index';
  }

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get enterName => 'Enter name';

  @override
  String get ageLabel => 'Age';

  @override
  String get enterAge => 'Enter age';

  @override
  String get safetySecurity => 'Safety & Security';

  @override
  String get promoCode => 'Promo Code';

  @override
  String get enterPromoCode => 'Enter Promo Code';

  @override
  String get applied => 'APPLIED';

  @override
  String get apply => 'APPLY';

  @override
  String get viewAvailableOffers => 'View available offers';

  @override
  String get discountPercent => 'Discount (10%)';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get payNow => 'PAY NOW';

  @override
  String get connectionError =>
      'Connection error. The payment server might be waking up. Please try again.';

  @override
  String get pleaseSelectPayment => 'Please select a payment method.';

  @override
  String get paymentSuccessCashback =>
      'Payment Successful! Cashback credited to AI Wallet.';

  @override
  String get completePayment => 'Complete Payment';

  @override
  String get totalAmountLabel => 'TOTAL AMOUNT';

  @override
  String get bookingIdLabel => 'Booking ID';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get preparingSecurePayment => 'Preparing secure payment...';

  @override
  String reviewsForBus(String busNumber) {
    return 'Reviews for $busNumber';
  }

  @override
  String ratingSummary(double rating, int count) {
    return '$rating / 5.0 ($count ratings)';
  }

  @override
  String reviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get cheapest => 'CHEAPEST';

  @override
  String get bestRated => 'BEST RATED';

  @override
  String get earliest => 'EARLIEST';

  @override
  String saveAmount(String amount) {
    return 'Save ₹$amount';
  }

  @override
  String get fromLabel => 'From ';

  @override
  String seatsAvailable(int count) {
    return '$count Seats';
  }

  @override
  String flashOffer(int amount) {
    return 'Flash Offer: ₹$amount off per seat!';
  }

  @override
  String get brandNewBus => 'Brand New Bus';

  @override
  String get busSafetyCheck => 'Bus Safety Check';

  @override
  String get aiPriceAnalysis => 'AI Price Analysis';

  @override
  String pricePrediction(int percent, int hours) {
    return 'Our AI predicts prices will rise by $percent% in the next $hours hours due to high demand.';
  }

  @override
  String get bestTimeToBook =>
      'Best time to book! Prices are currently lower than average.';

  @override
  String get voiceSearchHint => 'Try saying \"AC buses to Hyderabad\"';

  @override
  String get sortBy => 'Sort By';

  @override
  String get priceSort => 'Price';

  @override
  String get ratingSort => 'Rating';

  @override
  String get timeSort => 'Time';

  @override
  String get boardingPoints => 'Boarding Points';

  @override
  String get droppingPoints => 'Dropping Points';

  @override
  String get operators => 'Operators';

  @override
  String get anywhere => 'Anywhere';

  @override
  String get selectDate => 'Select Date';

  @override
  String get feedbackSuccess => 'Thank you! Your feedback matters.';

  @override
  String get writeReview => 'WRITE A REVIEW';

  @override
  String get offers_label => 'Offers';

  @override
  String get sortFilters => 'Sort & Filters';

  @override
  String get searchHint => 'Search bus, type or amenities...';

  @override
  String get newBuses => 'New Buses';

  @override
  String get abhiAssured => 'Abhi Assured';

  @override
  String get busDescription => 'VE AC Sleeper';

  @override
  String get morning => 'Morning';

  @override
  String get evening => 'Evening';

  @override
  String get seater => 'Seater';

  @override
  String get somethingWentWrong => 'Oops! Something went wrong';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get noBusesFound => 'No Buses Found';

  @override
  String get noBusesMessage =>
      'We couldn\'t find any buses for this route today. Try another route or date.';

  @override
  String get groupDiscountApplied =>
      'Group Discount Applied! You saved 10% on this booking.';

  @override
  String get addMoreForDiscount =>
      'Add 1 more seat to get a 10% Group Discount!';

  @override
  String seatsLabel(String seats) {
    return 'Seats: $seats';
  }

  @override
  String get trackBus => 'Track Bus';

  @override
  String get refreshSeats => 'Refresh Seats';

  @override
  String journeySummary(Object date, Object route) {
    return '$route • $date';
  }

  @override
  String seatsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seats',
      one: '1 Seat',
    );
    return '$_temp0';
  }

  @override
  String get eTicket => 'E-Ticket';

  @override
  String get backToHome => 'BACK TO HOME';

  @override
  String get originLabel => 'ORIGIN';

  @override
  String get destinationLabel => 'DESTINATION';

  @override
  String get destinationWeather => 'Destination Weather';

  @override
  String get dateLabel => 'DATE';

  @override
  String get timeLabel => 'TIME';

  @override
  String get busNoLabel => 'BUS NO';

  @override
  String get seatsHeader => 'SEATS';

  @override
  String get priceLabel => 'PRICE';

  @override
  String get statusLabel => 'STATUS';

  @override
  String get scanForBoarding => 'SCAN FOR BOARDING';

  @override
  String get safetyInstructionText =>
      'Please reach the boarding point 15 minutes before the scheduled time. Carry a valid photo ID.';

  @override
  String get netBankingPayment => 'Net Banking';

  @override
  String get phonePePayment => 'PhonePe';

  @override
  String get gPayPayment => 'Google Pay';

  @override
  String get paytmPayment => 'Paytm';

  @override
  String weatherInCity(Object city, Object condition, Object temp) {
    return '$condition, $temp°C in $city';
  }

  @override
  String weatherBanner(
    String location,
    double temp,
    String condition,
    String message,
  ) {
    return 'Current weather in $location: $temp°C, $condition. $message';
  }

  @override
  String get rainyMessage => 'Expect travel delays.';

  @override
  String get sunnyMessage => 'Perfect for travel!';

  @override
  String get bookATicket => 'Book a Ticket';

  @override
  String get origin => 'Origin';

  @override
  String get destination => 'Destination';

  @override
  String get passengers => 'Passengers';

  @override
  String failedToLoadStops(Object error) {
    return 'Failed to load bus stops: $error';
  }

  @override
  String get pleaseFillDetails => 'Please fill all booking details.';

  @override
  String get busTicketing => 'BUS TICKETING';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get history => 'History';

  @override
  String get tracker => 'Tracker';

  @override
  String get parcels => 'Parcels';

  @override
  String get liveMap => 'Live Map';

  @override
  String get safety => 'Safety';

  @override
  String get support => 'Support';

  @override
  String get aiTravelInsight => 'AI Travel Insight';

  @override
  String get jioLocator => 'Jio Locator';

  @override
  String get aiTipDefault =>
      'Buses on common routes are usually 15% cheaper if booked before 9 AM. Traffic is expected to be light today.';

  @override
  String get aiRecommendationDefault => 'Recommended: Morning AC Buses';

  @override
  String aiTipRainy(Object traffic) {
    return 'Heavy rain expected. Traffic is $traffic. Expect delays on Mumbai-Pune route.';
  }

  @override
  String get aiRecommendationRainy => 'Safety Tip: Prefer Volvo/Sleeper';

  @override
  String aiTipHeavyTraffic(Object event) {
    return 'Heavy traffic alert! $event. We recommend booking a bus with a later departure or an earlier one.';
  }

  @override
  String get aiRecommendationHeavyTraffic => 'Travel Alert: Expect 30m delay';

  @override
  String aiTipHot(Object temp, Object traffic) {
    return 'High temperature alert ($temp°C). Traffic is $traffic. We recommend AC buses for a comfortable journey.';
  }

  @override
  String get aiRecommendationHot => 'Booking Tip: 40% AC seats left';

  @override
  String aiTipPerfect(
    Object city,
    Object condition,
    Object eventMessage,
    Object temp,
    Object traffic,
  ) {
    return 'It\'s $temp°C and $condition in $city. Traffic is $traffic. $eventMessage';
  }

  @override
  String get aiRecommendationPerfect => 'Travel Insight: Ideal conditions';

  @override
  String get userNotLoggedIn => 'User not logged in';

  @override
  String rebooking(Object route) {
    return 'Rebooking for $route...';
  }

  @override
  String get rateJourney => 'Rate your journey';

  @override
  String tripFeedback(Object busNumber) {
    return 'How was your trip with $busNumber?';
  }

  @override
  String get shareFeedback => 'Share your feedback (optional)';

  @override
  String get thankYouFeedback => 'Thank you for your feedback!';

  @override
  String get rebook => 'REBOOK';

  @override
  String get rateTrip => 'RATE TRIP';

  @override
  String get noBookings => 'No bookings found';

  @override
  String get startJourneyToday => 'Start your journey today!';

  @override
  String get aiWallet => 'AI Wallet';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get travelSavingsGoal => 'Travel Savings Goal';

  @override
  String nextTrip(Object city) {
    return 'Next Trip: $city';
  }

  @override
  String get saved => 'saved';

  @override
  String get goal => 'Goal';

  @override
  String get debit => 'Debit';

  @override
  String get credit => 'Credit';

  @override
  String get reward => 'Reward';

  @override
  String get currentBalance => 'Current Balance';

  @override
  String get savings => 'Savings';

  @override
  String get cashback => 'Cashback';

  @override
  String get addMoney => 'Add Money';

  @override
  String get scanAndPay => 'Scan & Pay';

  @override
  String get rewards => 'Rewards';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String noFilterTransactions(Object filter) {
    return 'No $filter transactions';
  }

  @override
  String get busTracker => 'Bus Tracker';

  @override
  String get enterBusNumber => 'Enter Bus Number (e.g. AP01-1234)';

  @override
  String busLabel(Object number) {
    return 'Bus: $number';
  }

  @override
  String typeLabel(Object type) {
    return 'Type: $type';
  }

  @override
  String get recentBookings => 'Your Recent Bookings';

  @override
  String get noActiveBookings => 'No active bookings to track.';

  @override
  String dateLabelWithParam(String date) {
    return 'Date: $date';
  }

  @override
  String errorLoadBus(Object error) {
    return 'Could not load bus details: $error';
  }

  @override
  String aiResponseBooking(Object busNumber) {
    return 'I can see your latest booking for $busNumber. Would you like to view the E-Ticket or track the bus location?';
  }

  @override
  String get aiResponseCancel =>
      'Cancellation is easy! Just go to \'My Bookings\', select your trip, and click \'Cancel\'. Refunds are processed instantly to your AI Wallet.';

  @override
  String get aiResponseRefund =>
      'Payments are secured via Razorpay/Stripe. If a transaction fails, refunds are initiated within 24 hours. Check your \'Wallet\' for status.';

  @override
  String aiResponseDelay(Object delay, Object route) {
    return 'Our AI predicts a $delay delay for the $route route due to traffic. You can track the real-time location using the \'Track\' button.';
  }

  @override
  String get aiResponseAmenities =>
      'Most of our Premium buses offer Free Wi-Fi, AC, charging ports, and water bottles. Look for the icons in the bus listing!';

  @override
  String get aiResponseDefault =>
      'That\'s an interesting question! I\'m still learning, but I can help you book tickets, track buses, or manage your wallet. What would you like to do next?';

  @override
  String get safetyPriority => 'Your safety is our priority';

  @override
  String get safetySubtitle =>
      'Manage your emergency contacts and safety preferences.';

  @override
  String get emergencyContact => 'Emergency Contact';

  @override
  String get emergencyDesc =>
      'This contact will be notified in case of an emergency during your trip.';

  @override
  String get addPhoneNumber => 'Add phone number';

  @override
  String get updateContact => 'Update Contact';

  @override
  String get activeFeatures => 'Active Features';

  @override
  String get shareLiveLocation => 'Share Live Location';

  @override
  String get shareLocationDesc =>
      'Automatically share your trip progress with emergency contacts.';

  @override
  String get highTemp => 'H';

  @override
  String get lowTemp => 'L';

  @override
  String get unknown => 'Unknown';

  @override
  String get arrivalAlerts => 'Arrival Alerts';

  @override
  String get arrivalAlertsDesc => 'Get notified 500m before your destination.';

  @override
  String get safetyTip =>
      'Keep your GPS on during the trip to enable \"Share Location\" and \"Arrival Alerts\".';

  @override
  String get exclusiveOffers => 'Exclusive Offers';

  @override
  String get moreDeals => 'More Deals for You';

  @override
  String get megaDeal => 'MEGA DEAL';

  @override
  String get cashbackHero => 'Get up to ₹200 Cashback';

  @override
  String get cashbackDesc => 'On all bookings above ₹500 using AI-Wallet.';

  @override
  String get claimNow => 'Claim Now';

  @override
  String get firstBookingOffer => '50% OFF on your first booking';

  @override
  String validUntil(Object date) {
    return 'Valid until $date';
  }

  @override
  String get weekendOffer => 'Flat 20% OFF on weekend trips';

  @override
  String get validWeekend => 'Valid for Sat & Sun bookings';

  @override
  String get studentOffer => '30% OFF for Students';

  @override
  String get studentOfferDesc => 'Requires valid student ID verification';

  @override
  String get goPremium => 'Go Premium';

  @override
  String get premiumDesc => 'Get 0% service fee and priority support.';

  @override
  String get upgrade => 'Upgrade';

  @override
  String get parcelService => 'Parcel Service';

  @override
  String get bookParcel => 'Book Parcel';

  @override
  String get trackParcel => 'Track Parcel';

  @override
  String get parcelHistory => 'Parcel History';

  @override
  String get senderDetails => 'Sender Details';

  @override
  String get senderName => 'Sender Name';

  @override
  String get senderPhone => 'Sender Phone';

  @override
  String get receiverDetails => 'Receiver Details';

  @override
  String get receiverName => 'Receiver Name';

  @override
  String get receiverPhone => 'Receiver Phone';

  @override
  String get parcelDetails => 'Parcel Details';

  @override
  String get originCity => 'Origin City';

  @override
  String get destinationCity => 'Destination City';

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get parcelType => 'Parcel Type';

  @override
  String get bookParcelNow => 'Book Parcel Now';

  @override
  String get enterTrackingNumber => 'Enter Tracking Number';

  @override
  String get trackingHint => 'e.g. PRL1700000000';

  @override
  String trackingStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get enterTrackingToSeeStatus =>
      'Enter a tracking number to see parcel status';

  @override
  String get bookingSuccessful => 'Booking Successful';

  @override
  String trackingNumberLabel(String number) {
    return 'Tracking Number: $number';
  }

  @override
  String totalPriceLabel(String price) {
    return 'Total Price: ₹$price';
  }

  @override
  String get trackingNote =>
      'Please note your tracking number to track your parcel.';

  @override
  String get trackNow => 'Track Now';

  @override
  String get ok => 'OK';

  @override
  String get noParcelBookings => 'No parcel bookings found.';

  @override
  String statusLabelWithParam(String status) {
    return 'Status: $status';
  }

  @override
  String priceLabelWithParam(String price) {
    return 'Price: ₹$price';
  }

  @override
  String get submit => 'Submit';

  @override
  String get price => 'Price';

  @override
  String get others => 'Others';

  @override
  String busArrivingDesc(String busNumber) {
    return 'Bus $busNumber is less than 500m away.';
  }

  @override
  String get routeLabel => 'Route';

  @override
  String get bookedOnLabel => 'Booked On';

  @override
  String get requiredField => 'Required';

  @override
  String get senderLabel => 'Sender';

  @override
  String get receiverLabel => 'Receiver';

  @override
  String get typeLabelParcel => 'Type';

  @override
  String get weightLabel => 'Weight';

  @override
  String get documents => 'Documents';

  @override
  String get electronics => 'Electronics';

  @override
  String get fragile => 'Fragile';

  @override
  String liveTrackingTitle(String busNumber) {
    return 'Live Tracking: $busNumber';
  }

  @override
  String get calculating => 'Calculating...';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get nextStopLabel => 'Next Stop: ';

  @override
  String get stopDriverMode => 'Stop Driver Mode';

  @override
  String get startDriverMode => 'Start Driver Mode';

  @override
  String get driverModeEnabled => 'Driver Mode Enabled: Sending GPS updates';

  @override
  String get driverModeDisabled => 'Driver Mode Disabled';

  @override
  String get busArrivingSoon => 'Bus Arriving Soon!';

  @override
  String get myProfile => 'My Profile';

  @override
  String get premiumMember => 'Premium Member';

  @override
  String get ticketsLabel => 'Tickets';

  @override
  String get pointsLabel => 'Points';

  @override
  String get refundsLabel => 'Refunds';

  @override
  String referEarn(String amount) {
    return 'Refer & Earn ₹$amount';
  }

  @override
  String get referDesc =>
      'Invite friends and get rewards on their first booking!';

  @override
  String get referralCodeCopied => 'Referral code copied!';

  @override
  String get copyLabel => 'COPY';

  @override
  String get savedPayments => 'Saved Payments';

  @override
  String get savedPaymentsDesc => 'Manage your cards and UPI IDs';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsDesc => 'Trip updates and offers';

  @override
  String get biometricLogin => 'Biometric Login';

  @override
  String get biometricDesc => 'Secure login using your fingerprint/face';

  @override
  String get biometricsNotAvailable =>
      'Biometrics not available on this device';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get helpSupportDesc => 'FAQs and customer care';

  @override
  String get logoutLabel => 'LOGOUT';

  @override
  String get searchBusesHint => 'Search buses or stops near you...';

  @override
  String get busRouteMap => 'Bus Route Map';

  @override
  String get noStopsFound => 'No stops found for this bus';

  @override
  String get keywordBooking => 'booking';

  @override
  String get keywordCancel => 'cancel';

  @override
  String get keywordRefund => 'refund';

  @override
  String get keywordPayment => 'payment';

  @override
  String get keywordDelay => 'delay';

  @override
  String get keywordStatus => 'status';

  @override
  String get keywordAmenities => 'amenities';

  @override
  String get keywordWifi => 'wifi';
}
