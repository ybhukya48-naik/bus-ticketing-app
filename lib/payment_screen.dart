import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:bus_ticketing_app/services/payment_gateway.dart';
import 'package:bus_ticketing_app/services/payment_gateway_factory.dart';
import 'package:bus_ticketing_app/services/upi_qr_gateway.dart';
import 'package:bus_ticketing_app/services/razorpay_gateway.dart';
import 'package:bus_ticketing_app/services/wallet_service.dart';
import 'package:bus_ticketing_app/services/auth_service.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';


class PaymentScreen extends StatefulWidget {
  final String bookingId;
  final double amount;
  final Bus? bus;
  final List<String>? selectedSeats;
  final String? date;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.amount,
    this.bus,
    this.selectedSeats,
    this.date,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentGateway? _currentPaymentGateway;
  PaymentGatewayFactory? _selectedPaymentGatewayFactory;
  bool _isLoading = false;

  late List<PaymentGatewayFactory> _gateways;

  @override
  void initState() {
    super.initState();
    _gateways = [
      UpiQrGatewayFactory(),
      RazorpayGatewayFactory(
        onSuccess: (id) => _showSuccessAndNavigate(),
        onError: (msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg))),
      ),
      NetBankingGatewayFactory(),
      StripeGatewayFactory(),
      PhonePeGatewayFactory(),
      GPayGatewayFactory(),
      PaytmGatewayFactory(),
    ];
    _selectedPaymentGatewayFactory = _gateways[0]; // Default to UPI QR
    _currentPaymentGateway = _selectedPaymentGatewayFactory?.createGateway(context);
    _currentPaymentGateway?.initialize();
    
    // Auto-generate QR if UPI is selected
    if (_currentPaymentGateway is UpiQrGateway) {
      _processPayment();
    }
  }

  @override
  void dispose() {
    _currentPaymentGateway?.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (_currentPaymentGateway != null) {
      setState(() {
        _isLoading = true;
      });
      
      try {
        debugPrint('Processing payment of ₹${widget.amount} for booking ${widget.bookingId}');
        
        // Using actual amount passed from passenger details
        await _currentPaymentGateway!.startPayment(widget.amount, widget.bookingId);
        
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          // If not UPI, navigate to success screen
          if (_currentPaymentGateway is! UpiQrGateway && _currentPaymentGateway is! RazorpayGateway) {
            _showSuccessAndNavigate();
          }
        }
      } catch (e) {
        debugPrint('Payment error caught in UI: $e');
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          String errorMessage = e.toString();
          if (errorMessage.contains('SocketException') || errorMessage.contains('TimeoutException')) {
            errorMessage = AppLocalizations.of(context)!.connectionError;
          } else if (errorMessage.contains('Exception:')) {
            errorMessage = errorMessage.split('Exception:').last.trim();
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: AppLocalizations.of(context)!.retry,
                textColor: Colors.white,
                onPressed: _processPayment,
              ),
            ),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseSelectPayment)),
      );
    }
  }

  void _showSuccessAndNavigate() async {
    // Process smart cashback
    final walletService = WalletService();
    final authService = AuthService();
    final token = await authService.getToken();
    if (token != null) {
      await walletService.processCashback(widget.amount, token);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.paymentSuccessCashback)),
    );
    
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (widget.bus != null && widget.selectedSeats != null && widget.date != null) {
        Navigator.pushReplacementNamed(
          context,
          '/ticket',
          arguments: {
            'bookingId': widget.bookingId,
            'bus': widget.bus!,
            'selectedSeats': widget.selectedSeats!,
            'date': widget.date!,
            'totalAmount': widget.amount,
          },
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.completePayment,
          style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.totalAmountLabel,
                      style: TextStyle(
                        color: colorScheme.onPrimary.withValues(alpha: 0.7),
                        letterSpacing: 1.5,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹ ${widget.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: colorScheme.onPrimary,
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Divider(color: colorScheme.onPrimary.withValues(alpha: 0.2)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppLocalizations.of(context)!.bookingIdLabel, style: TextStyle(color: colorScheme.onPrimary.withValues(alpha: 0.7))),
                        Text(
                          widget.bookingId,
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              Text(
                AppLocalizations.of(context)!.paymentMethod,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              
              // Custom Payment Selector
              ..._gateways.map((factory) => _buildPaymentOption(factory, colorScheme)),
              
              const SizedBox(height: 24),
              
              // QR Display Area
              if (_isLoading)
                Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: colorScheme.primary),
                      const SizedBox(height: 20),
                      Text(
                        AppLocalizations.of(context)!.preparingSecurePayment,
                        style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              else if (_currentPaymentGateway is UpiQrGateway && (_currentPaymentGateway as UpiQrGateway).upiUrl != null)
                _buildQrSection(colorScheme)
              else
                // Pay Button
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.payNow,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(PaymentGatewayFactory factory, ColorScheme colorScheme) {
    final bool isSelected = _selectedPaymentGatewayFactory == factory;
    String name = factory.runtimeType.toString().replaceAll('GatewayFactory', '');
    IconData icon = Icons.payment_rounded;
    Color iconColor = colorScheme.primary;

    if (factory is RazorpayGatewayFactory) {
      name = AppLocalizations.of(context)!.razorpayPayment;
      icon = Icons.security_rounded;
      iconColor = const Color(0xFF3399FF);
    } else if (factory is UpiQrGatewayFactory) {
      name = AppLocalizations.of(context)!.upiQrPayment;
      icon = Icons.qr_code_scanner_rounded;
      iconColor = const Color(0xFF673AB7);
    } else if (factory is StripeGatewayFactory) {
      name = AppLocalizations.of(context)!.payWithStripe;
      icon = Icons.credit_card_rounded;
      iconColor = const Color(0xFF6772E5);
    } else if (factory is NetBankingGatewayFactory) {
      name = AppLocalizations.of(context)!.netBankingPayment;
      icon = Icons.account_balance_rounded;
      iconColor = Colors.teal;
    } else if (factory is PhonePeGatewayFactory) {
      name = AppLocalizations.of(context)!.phonePePayment;
      icon = Icons.account_balance_wallet_rounded;
      iconColor = Colors.deepPurple;
    } else if (factory is GPayGatewayFactory) {
      name = AppLocalizations.of(context)!.gPayPayment;
      icon = Icons.payment_rounded;
      iconColor = Colors.blue;
    } else if (factory is PaytmGatewayFactory) {
      name = AppLocalizations.of(context)!.paytmPayment;
      icon = Icons.payment_rounded;
      iconColor = Colors.lightBlue;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentPaymentGateway?.dispose();
          _selectedPaymentGatewayFactory = factory;
          _currentPaymentGateway = _selectedPaymentGatewayFactory?.createGateway(context);
          _currentPaymentGateway?.initialize();
          
          if (_currentPaymentGateway is UpiQrGateway) {
            _processPayment();
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? iconColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? iconColor.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? iconColor : colorScheme.onSurface,
                ),
              ),
            ),
            if (isSelected)
              Container(
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
              )
            else
              Icon(Icons.circle_outlined, color: colorScheme.onSurface.withValues(alpha: 0.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildQrSection(ColorScheme colorScheme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white, // QR needs white background usually for scanning
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: QrImageView(
            data: (_currentPaymentGateway as UpiQrGateway).upiUrl!,
            version: QrVersions.auto,
            size: 200.0,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: Color(0xFF1D1B20),
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: Color(0xFF1D1B20),
            ),
            errorCorrectionLevel: QrErrorCorrectLevel.H,
            gapless: false,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          AppLocalizations.of(context)!.scanToPay,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)!.upiAppsInfo,
          style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 14),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _showSuccessAndNavigate,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: colorScheme.primary, width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            icon: Icon(Icons.check_circle_outline, color: colorScheme.primary),
            label: Text(
              AppLocalizations.of(context)!.iHavePaid,
              style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
