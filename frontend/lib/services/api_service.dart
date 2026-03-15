import '../core/services/auth_api_service.dart';
import '../core/services/booking_api_service.dart';
import '../core/services/bus_api_service.dart';
import '../core/services/payment_api_service.dart';
import '../core/services/tracking_api_service.dart';
import '../core/services/wallet_api_service.dart';

class ApiService {
  final AuthApiService auth = AuthApiService();
  final BusApiService bus = BusApiService();
  final BookingApiService booking = BookingApiService();
  final PaymentApiService payment = PaymentApiService();
  final WalletApiService wallet = WalletApiService();
  final TrackingApiService tracking = TrackingApiService();
}
