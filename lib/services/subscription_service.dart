
import 'supabase_service.dart';
import 'package:flutter/foundation.dart';

class SubscriptionService {
  SubscriptionService._();

  static final _supabase = SupabaseService.client;

  // ============================================================
  // CHECK IF USER IS PRO
  // ============================================================

  static Future<bool> isPro() async {
    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        debugPrint('SUBSCRIPTION CHECK: NO USER');
        return false;
      }

      final response = await _supabase.rpc('is_pro_entitled');

      final isPro = response == true;

      debugPrint('SUBSCRIPTION DEBUG USER: ${user.id}');
      debugPrint('SUBSCRIPTION CHECK: PRO = $isPro');

      return isPro;
    } catch (error) {
      debugPrint('SUBSCRIPTION CHECK ERROR: $error');
      return false;
    }
  }

  // ============================================================
  // USE FREE SIGNAL
  // ============================================================

  static Future<bool> consumeFreeSignal() async {
    final response = await _supabase.rpc(
      'consume_free_signal',
    );

    return response == true;
  }

  // ============================================================
  // CHECK IF FREE SIGNAL WAS USED TODAY
  // ============================================================

  static Future<bool> hasUsedFreeSignalToday() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      return false;
    }

    final response = await _supabase
        .from('signal_daily_usage')
        .select('id')
        .eq('user_id', user.id)
        .eq(
          'usage_date',
          DateTime.now()
              .toIso8601String()
              .substring(0, 10),
        )
        .maybeSingle();

    return response != null;
  }
}
