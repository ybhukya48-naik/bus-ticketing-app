// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Sistema de Billetes de Autobús';

  @override
  String get welcomeMessage => '¿A dónde vas hoy?';

  @override
  String get searchBuses => 'Buscar Autobuses';

  @override
  String get from => 'Desde';

  @override
  String get to => 'Hasta';

  @override
  String get date => 'Fecha';

  @override
  String get profile => 'Perfil';

  @override
  String get wallet => 'Billetera';

  @override
  String get myTickets => 'Mis Billetes';

  @override
  String get settings => 'Ajustes';

  @override
  String get popularRoutes => 'Rutas Populares';

  @override
  String get seeAll => 'Ver Todo';

  @override
  String startingFrom(String price) {
    return 'Desde $price';
  }

  @override
  String get advancedFilters => 'Filtros Avanzados';

  @override
  String get busType => 'Tipo de Autobús';

  @override
  String get priceRange => 'Rango de Precios';

  @override
  String get all => 'Todos';

  @override
  String get sleeper => 'Cama';

  @override
  String get ac => 'AC';

  @override
  String get nonAc => 'Sin AC';

  @override
  String get luxury => 'Lujo';

  @override
  String get selectSourceDest => 'Por favor seleccione origen y destino';

  @override
  String foundNearestStop(String stopName) {
    return 'Parada más cercana encontrada: $stopName';
  }

  @override
  String get listening => 'Escuchando...';

  @override
  String get locationServicesDisabled =>
      'Los servicios de ubicación están desactivados.';

  @override
  String get locationPermissionsDenied =>
      'Los permisos de ubicación han sido denegados';

  @override
  String get locationPermissionsPermanentlyDenied =>
      'Los permisos de ubicación están denegados permanentemente.';

  @override
  String get welcomeBack => 'Bienvenido de nuevo';

  @override
  String get signInToContinue => 'Inicia sesión para continuar tu viaje';

  @override
  String get usernameOrEmail => 'Nombre de usuario o Correo';

  @override
  String get password => 'Contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get login => 'INICIAR SESIÓN';

  @override
  String get or => 'O';

  @override
  String get loginWithBiometrics => 'Iniciar sesión con Biometría';

  @override
  String get dontHaveAccount => '¿No tienes una cuenta? ';

  @override
  String get signUp => 'Regístrate';

  @override
  String get loginSuccessful => '¡Inicio de sesión exitoso!';

  @override
  String get loginFailed =>
      'Error al iniciar sesión. Por favor, comprueba tus credenciales.';

  @override
  String get enterBothCredentials =>
      'Por favor, introduce el nombre de usuario y la contraseña';

  @override
  String get serverWakingUp =>
      'El servidor se está despertando. Esto puede tardar hasta un minuto...';

  @override
  String get serverTakingTooLong =>
      'El servidor tarda demasiado en responder. Inténtalo de nuevo en 30 segundos.';

  @override
  String get retry => 'REINTENTAR';

  @override
  String get createAccount => 'Crear Cuenta';

  @override
  String get joinUsBetterJourney => 'Únete a nosotros para un mejor viaje';

  @override
  String get fullName => 'Nombre Completo';

  @override
  String get emailAddress => 'Correo Electrónico';

  @override
  String get confirmPassword => 'Confirmar Contraseña';

  @override
  String get fillAllFields => 'Por favor, complete todos los campos';

  @override
  String get passwordsDoNotMatch => '¡Las contraseñas no coinciden!';

  @override
  String get registrationSuccessful =>
      '¡Registro exitoso! Por favor, inicie sesión.';

  @override
  String get startingRegistration =>
      'Iniciando registro. Conectando al servidor...';

  @override
  String get stillWaitingForServer =>
      'Aún esperando al servidor. Está tardando más de lo habitual, por favor permanezca en esta pantalla...';

  @override
  String get almostThereServerReady =>
      '¡Casi listo! El servidor está casi preparado. Gracias por su paciencia.';

  @override
  String get alreadyHaveAccount => '¿Ya tienes una cuenta? ';

  @override
  String get signIn => 'Iniciar Sesión';

  @override
  String get sos => 'SOS';

  @override
  String get estimatedArrival => 'Llegada Estimada';

  @override
  String get distance => 'Distancia';

  @override
  String busInRoute(String location) {
    return 'El autobús está actualmente en $location';
  }

  @override
  String get viewStops => 'Ver Paradas';

  @override
  String get liveLocationCopied =>
      '¡Enlace de ubicación en vivo copiado al portapapeles! Compártelo con tu familia.';

  @override
  String get emergencySos => 'SOS de Emergencia';

  @override
  String get sosConfirmation =>
      'Esto enviará su ubicación en vivo y los detalles del autobús a los servicios de emergencia y a sus contactos de emergencia registrados. ¿Desea continuar?';

  @override
  String get cancel => 'CANCELAR';

  @override
  String get triggerSos => 'ACTIVAR SOS';

  @override
  String get sosAlertActive => 'Alerta SOS Activa';

  @override
  String get sosHelpOnWay =>
      'Ubicación compartida con las autoridades y contactos de emergencia. La ayuda está en camino.';

  @override
  String get dismiss => 'Descartar Alerta';

  @override
  String get myBookings => 'Mis Reservas';

  @override
  String get eTicketWallet => 'Billetera de Boletos Electrónicos';

  @override
  String get availableOffline =>
      'Disponible fuera de línea para abordaje rápido';

  @override
  String get cancelTicket => 'Cancelar Boleto';

  @override
  String get cancelConfirmation =>
      '¿Está seguro de que desea cancelar este boleto? El reembolso se acreditará a su Billetera AI.';

  @override
  String get yesCancel => 'SÍ, CANCELAR';

  @override
  String get no => 'NO';

  @override
  String get cancellationSubmitted => 'Cancelación enviada con éxito.';

  @override
  String get errorCancelling =>
      'Error al cancelar la reserva. Por favor, inténtelo de nuevo.';

  @override
  String get track => 'Rastrear';

  @override
  String get wallet_btn => 'BILLETERA';

  @override
  String get cancel_btn => 'CANCELAR';

  @override
  String get trackingNotAvailable =>
      'Seguimiento no disponible para esta reserva';

  @override
  String errorLoadingTracking(String error) {
    return 'Error al cargar el seguimiento: $error';
  }

  @override
  String get busNumber => 'Número de Bus';

  @override
  String get route => 'Ruta';

  @override
  String get seats => 'Asientos';

  @override
  String get status => 'Estado';

  @override
  String get downloadPdf => 'DESCARGAR PDF';

  @override
  String downloadingTicket(String busNumber) {
    return 'Descargando Boleto Electrónico para $busNumber...';
  }

  @override
  String get ticketSaved => '¡Boleto Electrónico guardado en descargas!';

  @override
  String get confirmed => 'CONFIRMADO';

  @override
  String get boardingPass => 'Tarjeta de Embarque';

  @override
  String get tapToEnlarge => 'Toca para ampliar QR';

  @override
  String get close => 'CERRAR';

  @override
  String get aiAssistant => 'IA de Viaje';

  @override
  String get aiOnline => 'Siempre en Línea';

  @override
  String get aiGreeting =>
      '¡Hola! Soy tu Asistente de Viajes con IA. ¿Cómo puedo ayudarte con tu viaje hoy?';

  @override
  String get askAnything => 'Pregunta cualquier cosa...';

  @override
  String get aiThinking => 'IA está pensando';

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
  String get payWithStripe => 'Pagar con Stripe';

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
  String get selectSeats => 'SELECCIONAR ASIENTOS';

  @override
  String get pleaseLoginToBook =>
      'Por favor, inicie sesión para reservar asientos';

  @override
  String get seatAlreadyLocked =>
      'El asiento ya está bloqueado por otro usuario';

  @override
  String get refresh => 'Actualizar';

  @override
  String get maxSeatsReached => 'Se permiten máximo 6 asientos';

  @override
  String get sessionExpired => 'Sesión Expirada';

  @override
  String get sessionExpiredMessage =>
      'Su sesión de bloqueo de asientos ha expirado por seguridad. Por favor, reinicie.';

  @override
  String get restart => 'Reiniciar';

  @override
  String get continue_btn => 'Continuar';

  @override
  String get male => 'Masculino';

  @override
  String get female => 'Femenino';

  @override
  String get other => 'Otro';

  @override
  String get promoApplied =>
      '¡Código promocional aplicado! 10% de descuento añadido.';

  @override
  String get invalidPromo => 'Código promocional inválido';

  @override
  String get availableOffers => 'Ofertas Disponibles';

  @override
  String get flat10Off => '10% de DESCUENTO';

  @override
  String get maxDiscount200 => 'Descuento máximo hasta ₹200';

  @override
  String get firstTripSpecial => 'Especial Primer Viaje';

  @override
  String get flat100Off => '₹100 de DESCUENTO en tu primera reserva';

  @override
  String get fareBreakdown => 'Desglose de Tarifa';

  @override
  String baseFare(int count) {
    return 'Tarifa Base ($count Asientos)';
  }

  @override
  String get bookingDiscount => 'Descuento de Reserva';

  @override
  String get promoDiscount => 'Descuento Promocional';

  @override
  String get convenienceFee => 'Tarifa de Conveniencia';

  @override
  String get totalPayable => 'Total a Pagar';

  @override
  String get pleaseLoginFirst => 'Por favor, inicie sesión primero';

  @override
  String failedToCreateBooking(String error) {
    return 'Error al crear la reserva: $error';
  }

  @override
  String get safetyFeatures => 'Funciones de Seguridad';

  @override
  String get womenSafetyMode => 'Modo de Seguridad para Mujeres';

  @override
  String get womenSafetyDesc =>
      'Priorice los autobuses con calificaciones de seguridad más altas y asientos solo para mujeres.';

  @override
  String get emergencyContactNumber => 'Número de Contacto de Emergencia';

  @override
  String get requiredForSafetyMode => 'Requerido para el Modo de Seguridad';

  @override
  String savingsMessage(String amount) {
    return '¡Genial! Estás ahorrando ₹$amount en esta reserva';
  }

  @override
  String inclusivePromoDiscount(String amount) {
    return 'Incluye ₹$amount de descuento promocional';
  }

  @override
  String get details => 'Detalles';

  @override
  String get contactInformation => 'Información de Contacto';

  @override
  String get ticketsUpdatesDesc => 'Para boletos y actualizaciones del viaje';

  @override
  String get safe => 'Seguro';

  @override
  String get emailId => 'Correo Electrónico';

  @override
  String get enterValidEmail => 'Ingrese un correo válido';

  @override
  String get mobileNumber => 'Número de Móvil';

  @override
  String get enterValidPhone => 'Ingrese un número de teléfono válido';

  @override
  String get passengerDetails => 'Detalles del Pasajero';

  @override
  String passengerIndex(int index) {
    return 'Pasajero $index';
  }

  @override
  String seatIndex(int index) {
    return 'Asiento $index';
  }

  @override
  String get fullNameLabel => 'Nombre Completo';

  @override
  String get enterName => 'Ingrese el nombre';

  @override
  String get ageLabel => 'Edad';

  @override
  String get enterAge => 'Ingrese la edad';

  @override
  String get safetySecurity => 'Seguridad y Protección';

  @override
  String get promoCode => 'Código Promocional';

  @override
  String get enterPromoCode => 'Ingrese Código Promocional';

  @override
  String get applied => 'APLICADO';

  @override
  String get apply => 'APLICAR';

  @override
  String get viewAvailableOffers => 'Ver ofertas disponibles';

  @override
  String get discountPercent => 'Descuento (10%)';

  @override
  String get totalAmount => 'Monto Total';

  @override
  String get payNow => 'PAGAR AHORA';

  @override
  String get connectionError =>
      'Error de conexión. El servidor de pago podría estar despertando. Inténtelo de nuevo.';

  @override
  String get pleaseSelectPayment => 'Por favor, seleccione un método de pago.';

  @override
  String get paymentSuccessCashback =>
      '¡Pago Exitoso! Cashback acreditado en la Billetera AI.';

  @override
  String get completePayment => 'Completar Pago';

  @override
  String get totalAmountLabel => 'MONTO TOTAL';

  @override
  String get bookingIdLabel => 'ID de Reserva';

  @override
  String get paymentMethod => 'Método de Pago';

  @override
  String get preparingSecurePayment => 'Preparando pago seguro...';

  @override
  String reviewsForBus(String busNumber) {
    return 'Reseñas para $busNumber';
  }

  @override
  String ratingSummary(double rating, int count) {
    return '$rating / 5.0 ($count calificaciones)';
  }

  @override
  String reviewsCount(int count) {
    return '$count reseñas';
  }

  @override
  String get cheapest => 'MÁS BARATO';

  @override
  String get bestRated => 'MEJOR CALIFICADO';

  @override
  String get earliest => 'MÁS TEMPRANO';

  @override
  String saveAmount(String amount) {
    return 'Ahorra ₹$amount';
  }

  @override
  String get fromLabel => 'Desde ';

  @override
  String seatsAvailable(int count) {
    return '$count Asientos';
  }

  @override
  String flashOffer(int amount) {
    return 'Oferta Relámpago: ¡₹$amount de descuento por asiento!';
  }

  @override
  String get brandNewBus => 'Bus Totalmente Nuevo';

  @override
  String get busSafetyCheck => 'Control de Seguridad del Bus';

  @override
  String get aiPriceAnalysis => 'Análisis de Precios por IA';

  @override
  String pricePrediction(int percent, int hours) {
    return 'Nuestra IA predice que los precios subirán un $percent% en las próximas $hours horas debido a la alta demanda.';
  }

  @override
  String get bestTimeToBook =>
      '¡El mejor momento para reservar! Los precios son actualmente más bajos que el promedio.';

  @override
  String get voiceSearchHint => 'Intente decir \"buses AC a Hyderabad\"';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get priceSort => 'Precio';

  @override
  String get ratingSort => 'Calificación';

  @override
  String get timeSort => 'Hora';

  @override
  String get boardingPoints => 'Puntos de Embarque';

  @override
  String get droppingPoints => 'Puntos de Descenso';

  @override
  String get operators => 'Operadores';

  @override
  String get anywhere => 'Cualquier lugar';

  @override
  String get selectDate => 'Seleccionar Fecha';

  @override
  String get feedbackSuccess => '¡Gracias! Su opinión importa.';

  @override
  String get writeReview => 'ESCRIBIR UNA RESEÑA';

  @override
  String get offers_label => 'Ofertas';

  @override
  String get sortFilters => 'Ordenar y Filtrar';

  @override
  String get searchHint => 'Buscar bus, tipo o servicios...';

  @override
  String get newBuses => 'Buses Nuevos';

  @override
  String get abhiAssured => 'Abhi Asegurado';

  @override
  String get busDescription => 'VE AC Cama';

  @override
  String get morning => 'Mañana';

  @override
  String get evening => 'Tarde';

  @override
  String get seater => 'Asiento';

  @override
  String get somethingWentWrong => '¡Vaya! Algo salió mal';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get noBusesFound => 'No se encontraron autobuses';

  @override
  String get noBusesMessage =>
      'No pudimos encontrar ningún autobús para esta ruta hoy. Prueba con otra ruta o fecha.';

  @override
  String get groupDiscountApplied =>
      '¡Descuento de grupo aplicado! Ahorraste un 10% en esta reserva.';

  @override
  String get addMoreForDiscount =>
      '¡Agrega 1 asiento más para obtener un 10% de descuento de grupo!';

  @override
  String seatsLabel(String seats) {
    return 'Asientos: $seats';
  }

  @override
  String get trackBus => 'Rastrear Autobús';

  @override
  String get refreshSeats => 'Actualizar Asientos';

  @override
  String journeySummary(Object date, Object route) {
    return '$route • $date';
  }

  @override
  String seatsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Asientos',
      one: '1 Asiento',
    );
    return '$_temp0';
  }

  @override
  String get eTicket => 'Boleto Electrónico';

  @override
  String get backToHome => 'VOLVER AL INICIO';

  @override
  String get originLabel => 'ORIGEN';

  @override
  String get destinationLabel => 'DESTINO';

  @override
  String get destinationWeather => 'Clima en el Destino';

  @override
  String get dateLabel => 'FECHA';

  @override
  String get timeLabel => 'HORA';

  @override
  String get busNoLabel => 'BUS NO';

  @override
  String get seatsHeader => 'ASIENTOS';

  @override
  String get priceLabel => 'PRECIO';

  @override
  String get statusLabel => 'ESTADO';

  @override
  String get scanForBoarding => 'ESCANEAR PARA EMBARCAR';

  @override
  String get safetyInstructionText =>
      'Por favor, llegue al punto de embarque 15 minutos antes de la hora programada. Lleve una identificación oficial con foto.';

  @override
  String get netBankingPayment => 'Banca en Línea';

  @override
  String get phonePePayment => 'PhonePe';

  @override
  String get gPayPayment => 'Google Pay';

  @override
  String get paytmPayment => 'Paytm';

  @override
  String weatherInCity(Object city, Object condition, Object temp) {
    return '$condition, $temp°C en $city';
  }

  @override
  String weatherBanner(
    String location,
    double temp,
    String condition,
    String message,
  ) {
    return 'Clima actual en $location: $temp°C, $condition. $message';
  }

  @override
  String get rainyMessage => 'Espere retrasos en el viaje.';

  @override
  String get sunnyMessage => '¡Perfecto para viajar!';

  @override
  String get bookATicket => 'Reservar un Billete';

  @override
  String get origin => 'Origen';

  @override
  String get destination => 'Destino';

  @override
  String get passengers => 'Pasajeros';

  @override
  String failedToLoadStops(Object error) {
    return 'Error al cargar las paradas de autobús: $error';
  }

  @override
  String get pleaseFillDetails =>
      'Por favor, complete todos los detalles de la reserva.';

  @override
  String get busTicketing => 'BILLETES DE AUTOBÚS';

  @override
  String get quickActions => 'Acciones Rápidas';

  @override
  String get history => 'Historial';

  @override
  String get tracker => 'Rastreador';

  @override
  String get parcels => 'Paquetes';

  @override
  String get liveMap => 'Mapa en Vivo';

  @override
  String get safety => 'Seguridad';

  @override
  String get support => 'Soporte';

  @override
  String get aiTravelInsight => 'Información de Viaje IA';

  @override
  String get jioLocator => 'Localizador Jio';

  @override
  String get aiTipDefault =>
      'Los autobuses en rutas comunes suelen ser un 15% más baratos si se reservan antes de las 9 AM. Se espera que el tráfico sea ligero hoy.';

  @override
  String get aiRecommendationDefault =>
      'Recomendado: Autobuses AC por la mañana';

  @override
  String aiTipRainy(Object traffic) {
    return 'Se esperan lluvias intensas. El tráfico es $traffic. Espere retrasos en la ruta Mumbai-Pune.';
  }

  @override
  String get aiRecommendationRainy =>
      'Consejo de Seguridad: Prefiera Volvo/Cama';

  @override
  String aiTipHeavyTraffic(Object event) {
    return '¡Alerta de tráfico pesado! $event. Recomendamos reservar un autobús con una salida posterior o una anterior.';
  }

  @override
  String get aiRecommendationHeavyTraffic =>
      'Alerta de Viaje: Espere 30 min de retraso';

  @override
  String aiTipHot(Object temp, Object traffic) {
    return 'Alerta de alta temperatura ($temp°C). El tráfico es $traffic. Recomendamos autobuses AC para un viaje cómodo.';
  }

  @override
  String get aiRecommendationHot =>
      'Consejo de Reserva: Queda el 40% de los asientos AC';

  @override
  String aiTipPerfect(
    Object city,
    Object condition,
    Object eventMessage,
    Object temp,
    Object traffic,
  ) {
    return 'Hay $temp°C y $condition en $city. El tráfico es $traffic. $eventMessage';
  }

  @override
  String get aiRecommendationPerfect =>
      'Información de Viaje: Condiciones ideales';

  @override
  String get userNotLoggedIn => 'Usuario no identificado';

  @override
  String rebooking(Object route) {
    return 'Volviendo a reservar para $route...';
  }

  @override
  String get rateJourney => 'Califica tu viaje';

  @override
  String tripFeedback(Object busNumber) {
    return '¿Cómo fue tu viaje con $busNumber?';
  }

  @override
  String get shareFeedback => 'Comparte tu opinión (opcional)';

  @override
  String get thankYouFeedback => '¡Gracias por tus comentarios!';

  @override
  String get rebook => 'RESERVAR DE NUEVO';

  @override
  String get rateTrip => 'CALIFICAR VIAJE';

  @override
  String get noBookings => 'No se encontraron reservas';

  @override
  String get startJourneyToday => '¡Empieza tu viaje hoy!';

  @override
  String get aiWallet => 'Billetera IA';

  @override
  String get recentTransactions => 'Transacciones Recientes';

  @override
  String get travelSavingsGoal => 'Meta de Ahorro para Viajes';

  @override
  String nextTrip(Object city) {
    return 'Próximo viaje: $city';
  }

  @override
  String get saved => 'ahorrado';

  @override
  String get goal => 'Meta';

  @override
  String get debit => 'Débito';

  @override
  String get credit => 'Crédito';

  @override
  String get reward => 'Recompensa';

  @override
  String get currentBalance => 'Saldo Actual';

  @override
  String get savings => 'Ahorros';

  @override
  String get cashback => 'Cashback';

  @override
  String get addMoney => 'Añadir Dinero';

  @override
  String get scanAndPay => 'Escanear y Pagar';

  @override
  String get rewards => 'Recompensas';

  @override
  String get noTransactionsYet => 'Aún no hay transacciones';

  @override
  String noFilterTransactions(Object filter) {
    return 'No hay transacciones de $filter';
  }

  @override
  String get busTracker => 'Rastreador de Autobuses';

  @override
  String get enterBusNumber => 'Ingrese el número de autobús (ej. AP01-1234)';

  @override
  String busLabel(Object number) {
    return 'Autobús: $number';
  }

  @override
  String typeLabel(Object type) {
    return 'Tipo: $type';
  }

  @override
  String get recentBookings => 'Tus Reservas Recientes';

  @override
  String get noActiveBookings => 'No hay reservas activas para rastrear.';

  @override
  String dateLabelWithParam(String date) {
    return 'Fecha: $date';
  }

  @override
  String errorLoadBus(Object error) {
    return 'No se pudieron cargar los detalles del autobús: $error';
  }

  @override
  String aiResponseBooking(Object busNumber) {
    return 'Puedo ver su última reserva para $busNumber. ¿Le gustaría ver el boleto electrónico o rastrear la ubicación del autobús?';
  }

  @override
  String get aiResponseCancel =>
      '¡Cancelar es fácil! Simplemente vaya a \'Mis Reservas\', seleccione su viaje y haga clic en \'Cancelar\'. Los reembolsos se procesan instantáneamente a su Billetera IA.';

  @override
  String get aiResponseRefund =>
      'Los pagos están asegurados a través de Razorpay/Stripe. Si falla una transacción, los reembolsos se inician en 24 horas. Verifique su \'Billetera\' para ver el estado.';

  @override
  String aiResponseDelay(Object delay, Object route) {
    return 'Nuestra IA predice un retraso de $delay para la ruta $route debido al tráfico. Puede rastrear la ubicación en tiempo real usando el botón \'Rastrear\'.';
  }

  @override
  String get aiResponseAmenities =>
      'La mayoría de nuestros autobuses Premium ofrecen Wi-Fi gratuito, aire acondicionado, puertos de carga y botellas de agua. ¡Busque los íconos en el listado de autobuses!';

  @override
  String get aiResponseDefault =>
      '¡Esa es una pregunta interesante! Todavía estoy aprendiendo, pero puedo ayudarte a reservar boletos, rastrear autobuses o administrar tu billetera. ¿Qué te gustaría hacer a continuación?';

  @override
  String get safetyPriority => 'Tu seguridad es nuestra prioridad';

  @override
  String get safetySubtitle =>
      'Administre sus contactos de emergencia y preferencias de seguridad.';

  @override
  String get emergencyContact => 'Contacto de Emergencia';

  @override
  String get emergencyDesc =>
      'Este contacto será notificado en caso de una emergencia durante su viaje.';

  @override
  String get addPhoneNumber => 'Añadir número de teléfono';

  @override
  String get updateContact => 'Actualizar Contacto';

  @override
  String get activeFeatures => 'Funciones Activas';

  @override
  String get shareLiveLocation => 'Compartir Ubicación en Vivo';

  @override
  String get shareLocationDesc =>
      'Comparta automáticamente el progreso de su viaje con sus contactos de emergencia.';

  @override
  String get highTemp => 'A';

  @override
  String get lowTemp => 'B';

  @override
  String get unknown => 'Desconocido';

  @override
  String get arrivalAlerts => 'Alertas de Llegada';

  @override
  String get arrivalAlertsDesc =>
      'Reciba una notificación 500m antes de su destino.';

  @override
  String get safetyTip =>
      'Mantenga su GPS encendido durante el viaje para habilitar \"Compartir ubicación\" y \"Alertas de llegada\".';

  @override
  String get exclusiveOffers => 'Ofertas Exclusivas';

  @override
  String get moreDeals => 'Más Ofertas para Ti';

  @override
  String get megaDeal => 'MEGA OFERTA';

  @override
  String get cashbackHero => 'Obtén hasta ₹200 de Cashback';

  @override
  String get cashbackDesc =>
      'En todas las reservas superiores a ₹500 usando Billetera IA.';

  @override
  String get claimNow => 'Reclamar Ahora';

  @override
  String get firstBookingOffer => '50% de DESCUENTO en tu primera reserva';

  @override
  String validUntil(Object date) {
    return 'Válido hasta el $date';
  }

  @override
  String get weekendOffer => '20% de DESCUENTO fijo en viajes de fin de semana';

  @override
  String get validWeekend => 'Válido para reservas de sábados y domingos';

  @override
  String get studentOffer => '30% de DESCUENTO para Estudiantes';

  @override
  String get studentOfferDesc =>
      'Requiere verificación de identificación de estudiante válida';

  @override
  String get goPremium => 'Hazte Premium';

  @override
  String get premiumDesc =>
      'Obtén 0% de tarifa de servicio y soporte prioritario.';

  @override
  String get upgrade => 'Actualizar';

  @override
  String get parcelService => 'Servicio de Paquetería';

  @override
  String get bookParcel => 'Reservar Paquete';

  @override
  String get trackParcel => 'Rastrear Paquete';

  @override
  String get parcelHistory => 'Historial de Paquetes';

  @override
  String get senderDetails => 'Detalles del Remitente';

  @override
  String get senderName => 'Nombre del Remitente';

  @override
  String get senderPhone => 'Teléfono del Remitente';

  @override
  String get receiverDetails => 'Detalles del Destinatario';

  @override
  String get receiverName => 'Nombre del Destinatario';

  @override
  String get receiverPhone => 'Teléfono del Destinatario';

  @override
  String get parcelDetails => 'Detalles del Paquete';

  @override
  String get originCity => 'Ciudad de Origen';

  @override
  String get destinationCity => 'Ciudad de Destino';

  @override
  String get weightKg => 'Peso (kg)';

  @override
  String get parcelType => 'Tipo de Paquete';

  @override
  String get bookParcelNow => 'Reservar Paquete Ahora';

  @override
  String get enterTrackingNumber => 'Ingrese el número de seguimiento';

  @override
  String get trackingHint => 'ej. PRL1700000000';

  @override
  String trackingStatus(String status) {
    return 'Estado: $status';
  }

  @override
  String get enterTrackingToSeeStatus =>
      'Ingrese un número de seguimiento para ver el estado del paquete';

  @override
  String get bookingSuccessful => 'Reserva Exitosa';

  @override
  String trackingNumberLabel(String number) {
    return 'Número de Seguimiento: $number';
  }

  @override
  String totalPriceLabel(String price) {
    return 'Precio Total: ₹$price';
  }

  @override
  String get trackingNote =>
      'Por favor, anote su número de seguimiento para rastrear su paquete.';

  @override
  String get trackNow => 'Rastrear Ahora';

  @override
  String get ok => 'OK';

  @override
  String get noParcelBookings => 'No se encontraron reservas de paquetes.';

  @override
  String statusLabelWithParam(String status) {
    return 'Estado: $status';
  }

  @override
  String priceLabelWithParam(String price) {
    return 'Precio: ₹$price';
  }

  @override
  String get submit => 'Enviar';

  @override
  String get price => 'Precio';

  @override
  String get others => 'Otros';

  @override
  String busArrivingDesc(String busNumber) {
    return 'El autobús $busNumber está a menos de 500 m.';
  }

  @override
  String get routeLabel => 'Ruta';

  @override
  String get bookedOnLabel => 'Reservado El';

  @override
  String get requiredField => 'Obligatorio';

  @override
  String get senderLabel => 'Remitente';

  @override
  String get receiverLabel => 'Destinatario';

  @override
  String get typeLabelParcel => 'Tipo';

  @override
  String get weightLabel => 'Peso';

  @override
  String get documents => 'Documentos';

  @override
  String get electronics => 'Electrónica';

  @override
  String get fragile => 'Frágil';

  @override
  String liveTrackingTitle(String busNumber) {
    return 'Seguimiento en vivo: $busNumber';
  }

  @override
  String get calculating => 'Calculando...';

  @override
  String get distanceLabel => 'Distancia';

  @override
  String get nextStopLabel => 'Próxima parada: ';

  @override
  String get stopDriverMode => 'Detener modo conductor';

  @override
  String get startDriverMode => 'Iniciar modo conductor';

  @override
  String get driverModeEnabled =>
      'Modo conductor habilitado: enviando actualizaciones de GPS';

  @override
  String get driverModeDisabled => 'Modo conductor deshabilitado';

  @override
  String get busArrivingSoon => '¡El autobús llegará pronto!';

  @override
  String get myProfile => 'Mi Perfil';

  @override
  String get premiumMember => 'Miembro Premium';

  @override
  String get ticketsLabel => 'Billetes';

  @override
  String get pointsLabel => 'Puntos';

  @override
  String get refundsLabel => 'Reembolsos';

  @override
  String referEarn(String amount) {
    return 'Recomienda y Gana ₹$amount';
  }

  @override
  String get referDesc =>
      '¡Invita a tus amigos y obtén recompensas en su primera reserva!';

  @override
  String get referralCodeCopied => '¡Código de recomendación copiado!';

  @override
  String get copyLabel => 'COPIAR';

  @override
  String get savedPayments => 'Pagos Guardados';

  @override
  String get savedPaymentsDesc => 'Administra tus tarjetas e IDs de UPI';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsDesc => 'Actualizaciones de viaje y ofertas';

  @override
  String get biometricLogin => 'Inicio de Sesión Biométrico';

  @override
  String get biometricDesc => 'Inicio de sesión seguro con tu huella/rostro';

  @override
  String get biometricsNotAvailable =>
      'Biometría no disponible en este dispositivo';

  @override
  String get helpSupport => 'Ayuda y Soporte';

  @override
  String get helpSupportDesc => 'Preguntas frecuentes y atención al cliente';

  @override
  String get logoutLabel => 'CERRAR SESIÓN';

  @override
  String get searchBusesHint => 'Busca autobuses o paradas cerca de ti...';

  @override
  String get busRouteMap => 'Mapa de la Ruta del Autobús';

  @override
  String get noStopsFound => 'No se encontraron paradas para este autobús';

  @override
  String get keywordBooking => 'reserva';

  @override
  String get keywordCancel => 'cancelar';

  @override
  String get keywordRefund => 'reembolso';

  @override
  String get keywordPayment => 'pago';

  @override
  String get keywordDelay => 'retraso';

  @override
  String get keywordStatus => 'estado';

  @override
  String get keywordAmenities => 'servicios';

  @override
  String get keywordWifi => 'wifi';
}
