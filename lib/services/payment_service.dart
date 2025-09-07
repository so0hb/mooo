/*
 * خدمة الدفع - المحافظ اليمنية
 * 
 * تدعم:
 * - جيب (Jeeb)
 * - الكريمي (Al-Karimi) 
 * - جوالي (Jawali)
 */

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment_model.dart';

class PaymentService {
  static const String _baseUrl = 'https://api.example.com/payments';
  
  // معرفات المحافظ
  static const Map<String, String> _walletIds = {
    'jeeb': 'jeeb_merchant_id',
    'alkarimi': 'alkarimi_merchant_id', 
    'jawali': 'jawali_merchant_id',
  };
  
  // رسوم المحافظ
  static const Map<String, double> _walletFees = {
    'jeeb': 0.02,      // 2%
    'alkarimi': 0.025, // 2.5%
    'jawali': 0.03,    // 3%
  };

  /// حساب الرسوم
  static double calculateFees(String walletType, double amount) {
    final feeRate = _walletFees[walletType] ?? 0.0;
    return amount * feeRate;
  }

  /// حساب المبلغ الإجمالي مع الرسوم
  static double calculateTotalAmount(String walletType, double amount) {
    return amount + calculateFees(walletType, amount);
  }

  /// إنشاء طلب دفع
  static Future<PaymentRequest> createPaymentRequest({
    required String walletType,
    required double amount,
    required String currency,
    required String description,
    required String userId,
    required String referenceId,
    required PaymentType type,
    Map<String, dynamic>? metadata,
  }) async {
    final fees = calculateFees(walletType, amount);
    final totalAmount = amount + fees;
    
    final request = PaymentRequest(
      id: _generateRequestId(),
      walletType: walletType,
      amount: amount,
      fees: fees,
      totalAmount: totalAmount,
      currency: currency,
      description: description,
      userId: userId,
      referenceId: referenceId,
      type: type,
      status: PaymentStatus.pending,
      metadata: metadata ?? {},
      createdAt: DateTime.now(),
    );

    return request;
  }

  /// معالجة الدفع عبر جيب
  static Future<PaymentResponse> processJeebPayment(PaymentRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/jeeb/process'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_getJeebApiKey()}',
        },
        body: jsonEncode({
          'merchant_id': _walletIds['jeeb'],
          'amount': request.totalAmount,
          'currency': request.currency,
          'description': request.description,
          'reference_id': request.referenceId,
          'callback_url': '${_baseUrl}/jeeb/callback',
          'return_url': 'app://payment/success',
          'cancel_url': 'app://payment/cancel',
          'metadata': {
            'user_id': request.userId,
            'payment_id': request.id,
            'type': request.type.toString(),
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return PaymentResponse(
          success: true,
          transactionId: data['transaction_id'],
          paymentUrl: data['payment_url'],
          message: 'تم إنشاء طلب الدفع بنجاح',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          message: 'فشل في إنشاء طلب الدفع عبر جيب',
          error: response.body,
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        message: 'خطأ في الاتصال بخدمة جيب',
        error: e.toString(),
      );
    }
  }

  /// معالجة الدفع عبر الكريمي
  static Future<PaymentResponse> processAlkarimiPayment(PaymentRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/alkarimi/process'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_getAlkarimiApiKey()}',
        },
        body: jsonEncode({
          'merchant_code': _walletIds['alkarimi'],
          'amount': request.totalAmount,
          'currency': request.currency,
          'description': request.description,
          'order_id': request.referenceId,
          'callback_url': '${_baseUrl}/alkarimi/callback',
          'success_url': 'app://payment/success',
          'fail_url': 'app://payment/fail',
          'customer_info': {
            'user_id': request.userId,
            'payment_id': request.id,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return PaymentResponse(
          success: true,
          transactionId: data['transaction_id'],
          paymentUrl: data['checkout_url'],
          message: 'تم إنشاء طلب الدفع بنجاح',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          message: 'فشل في إنشاء طلب الدفع عبر الكريمي',
          error: response.body,
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        message: 'خطأ في الاتصال بخدمة الكريمي',
        error: e.toString(),
      );
    }
  }

  /// معالجة الدفع عبر جوالي
  static Future<PaymentResponse> processJawaliPayment(PaymentRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/jawali/process'),
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': _getJawaliApiKey(),
        },
        body: jsonEncode({
          'merchant_id': _walletIds['jawali'],
          'payment_amount': request.totalAmount,
          'currency_code': request.currency,
          'payment_description': request.description,
          'merchant_reference': request.referenceId,
          'notification_url': '${_baseUrl}/jawali/webhook',
          'redirect_url': 'app://payment/complete',
          'extra_data': {
            'user_id': request.userId,
            'payment_id': request.id,
            'payment_type': request.type.toString(),
          },
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return PaymentResponse(
          success: true,
          transactionId: data['payment_id'],
          paymentUrl: data['payment_link'],
          message: 'تم إنشاء طلب الدفع بنجاح',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          message: 'فشل في إنشاء طلب الدفع عبر جوالي',
          error: response.body,
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        message: 'خطأ في الاتصال بخدمة جوالي',
        error: e.toString(),
      );
    }
  }

  /// معالجة الدفع حسب نوع المحفظة
  static Future<PaymentResponse> processPayment(PaymentRequest request) async {
    switch (request.walletType) {
      case 'jeeb':
        return await processJeebPayment(request);
      case 'alkarimi':
        return await processAlkarimiPayment(request);
      case 'jawali':
        return await processJawaliPayment(request);
      default:
        return PaymentResponse(
          success: false,
          message: 'نوع المحفظة غير مدعوم',
          error: 'Unsupported wallet type: ${request.walletType}',
        );
    }
  }

  /// التحقق من حالة الدفع
  static Future<PaymentStatus> checkPaymentStatus(
    String transactionId,
    String walletType,
  ) async {
    try {
      String endpoint;
      Map<String, String> headers;

      switch (walletType) {
        case 'jeeb':
          endpoint = '$_baseUrl/jeeb/status/$transactionId';
          headers = {
            'Authorization': 'Bearer ${_getJeebApiKey()}',
          };
          break;
        case 'alkarimi':
          endpoint = '$_baseUrl/alkarimi/status/$transactionId';
          headers = {
            'Authorization': 'Bearer ${_getAlkarimiApiKey()}',
          };
          break;
        case 'jawali':
          endpoint = '$_baseUrl/jawali/status/$transactionId';
          headers = {
            'X-API-Key': _getJawaliApiKey(),
          };
          break;
        default:
          return PaymentStatus.failed;
      }

      final response = await http.get(
        Uri.parse(endpoint),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _parsePaymentStatus(data['status']);
      } else {
        return PaymentStatus.failed;
      }
    } catch (e) {
      return PaymentStatus.failed;
    }
  }

  /// إلغاء الدفع
  static Future<bool> cancelPayment(
    String transactionId,
    String walletType,
  ) async {
    try {
      String endpoint;
      Map<String, String> headers;

      switch (walletType) {
        case 'jeeb':
          endpoint = '$_baseUrl/jeeb/cancel/$transactionId';
          headers = {
            'Authorization': 'Bearer ${_getJeebApiKey()}',
          };
          break;
        case 'alkarimi':
          endpoint = '$_baseUrl/alkarimi/cancel/$transactionId';
          headers = {
            'Authorization': 'Bearer ${_getAlkarimiApiKey()}',
          };
          break;
        case 'jawali':
          endpoint = '$_baseUrl/jawali/cancel/$transactionId';
          headers = {
            'X-API-Key': _getJawaliApiKey(),
          };
          break;
        default:
          return false;
      }

      final response = await http.post(
        Uri.parse(endpoint),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// استرداد الدفع
  static Future<PaymentResponse> refundPayment({
    required String transactionId,
    required String walletType,
    required double amount,
    required String reason,
  }) async {
    try {
      String endpoint;
      Map<String, String> headers;
      Map<String, dynamic> body;

      switch (walletType) {
        case 'jeeb':
          endpoint = '$_baseUrl/jeeb/refund';
          headers = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${_getJeebApiKey()}',
          };
          body = {
            'transaction_id': transactionId,
            'refund_amount': amount,
            'reason': reason,
          };
          break;
        case 'alkarimi':
          endpoint = '$_baseUrl/alkarimi/refund';
          headers = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${_getAlkarimiApiKey()}',
          };
          body = {
            'original_transaction_id': transactionId,
            'refund_amount': amount,
            'refund_reason': reason,
          };
          break;
        case 'jawali':
          endpoint = '$_baseUrl/jawali/refund';
          headers = {
            'Content-Type': 'application/json',
            'X-API-Key': _getJawaliApiKey(),
          };
          body = {
            'payment_id': transactionId,
            'amount': amount,
            'description': reason,
          };
          break;
        default:
          return PaymentResponse(
            success: false,
            message: 'نوع المحفظة غير مدعوم للاسترداد',
          );
      }

      final response = await http.post(
        Uri.parse(endpoint),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return PaymentResponse(
          success: true,
          transactionId: data['refund_id'] ?? data['refund_transaction_id'],
          message: 'تم استرداد المبلغ بنجاح',
          data: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          message: 'فشل في استرداد المبلغ',
          error: response.body,
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        message: 'خطأ في عملية الاسترداد',
        error: e.toString(),
      );
    }
  }

  /// الحصول على المحافظ المدعومة
  static List<WalletInfo> getSupportedWallets() {
    return [
      WalletInfo(
        id: 'jeeb',
        name: 'جيب',
        nameEn: 'Jeeb',
        icon: 'assets/images/wallets/jeeb.png',
        color: '#1E40AF',
        fees: _walletFees['jeeb']!,
        isActive: true,
        description: 'محفظة جيب الإلكترونية - الأسرع والأكثر أماناً',
        features: [
          'دفع فوري',
          'حماية عالية',
          'دعم 24/7',
          'رسوم منخفضة',
        ],
      ),
      WalletInfo(
        id: 'alkarimi',
        name: 'الكريمي',
        nameEn: 'Al-Karimi',
        icon: 'assets/images/wallets/alkarimi.png',
        color: '#059669',
        fees: _walletFees['alkarimi']!,
        isActive: true,
        description: 'بنك الكريمي للتمويل الأصغر - خدمات مصرفية شاملة',
        features: [
          'تحويل سريع',
          'خدمات مصرفية',
          'فروع منتشرة',
          'ثقة وأمان',
        ],
      ),
      WalletInfo(
        id: 'jawali',
        name: 'جوالي',
        nameEn: 'Jawali',
        icon: 'assets/images/wallets/jawali.png',
        color: '#DC2626',
        fees: _walletFees['jawali']!,
        isActive: true,
        description: 'خدمات جوالي المالية - دفع عبر الهاتف',
        features: [
          'دفع بالرقم',
          'سهولة الاستخدام',
          'تغطية واسعة',
          'خدمة العملاء',
        ],
      ),
    ];
  }

  /// التحقق من صحة رقم المحفظة
  static bool validateWalletNumber(String walletType, String number) {
    switch (walletType) {
      case 'jeeb':
        // رقم جيب: يبدأ بـ +967 ويتكون من 9 أرقام
        return RegExp(r'^\+967[0-9]{9}$').hasMatch(number);
      case 'alkarimi':
        // رقم الكريمي: يبدأ بـ +967 ويتكون من 9 أرقام
        return RegExp(r'^\+967[0-9]{9}$').hasMatch(number);
      case 'jawali':
        // رقم جوالي: يبدأ بـ +967 ويتكون من 9 أرقام
        return RegExp(r'^\+967[0-9]{9}$').hasMatch(number);
      default:
        return false;
    }
  }

  // دوال مساعدة خاصة
  static String _generateRequestId() {
    return 'PAY_${DateTime.now().millisecondsSinceEpoch}_${_generateRandomString(6)}';
  }

  static String _generateRandomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(length, (index) => 
      chars[(DateTime.now().millisecondsSinceEpoch + index) % chars.length]
    ).join();
  }

  static PaymentStatus _parsePaymentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'processing':
        return PaymentStatus.pending;
      case 'completed':
      case 'success':
      case 'paid':
        return PaymentStatus.completed;
      case 'failed':
      case 'error':
        return PaymentStatus.failed;
      case 'cancelled':
      case 'canceled':
        return PaymentStatus.cancelled;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }

  // مفاتيح API (يجب تخزينها بشكل آمن في الإنتاج)
  static String _getJeebApiKey() {
    // في الإنتاج، احصل على المفتاح من متغيرات البيئة أو خدمة آمنة
    return 'jeeb_api_key_here';
  }

  static String _getAlkarimiApiKey() {
    return 'alkarimi_api_key_here';
  }

  static String _getJawaliApiKey() {
    return 'jawali_api_key_here';
  }
}

