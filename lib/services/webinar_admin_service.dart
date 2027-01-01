import 'package:supabase_flutter/supabase_flutter.dart';
import 'affinity_admin_service.dart';
import 'backend_service.dart';

/// Management uses the signed-in user's token. Every RPC checks the admin list.
abstract class WebinarAdminRepository {
  String? get userId;
  Stream<void>? get authChanges;
  Future<bool> allowed();
  Future<Map<String, dynamic>> request(
    String action, [
    Map<String, dynamic> data = const {},
  ]);
}

class SupabaseWebinarAdminRepository implements WebinarAdminRepository {
  const SupabaseWebinarAdminRepository();
  @override
  String? get userId => BackendService.user?.id;
  @override
  Stream<void>? get authChanges => BackendService.authChanges?.map((_) {});
  @override
  Future<bool> allowed() => AffinityAdminService.isAdmin();
  @override
  Future<Map<String, dynamic>> request(
    String action, [
    Map<String, dynamic> data = const {},
  ]) async {
    if (userId == null) throw StateError('Sign in with a Pactus admin account.');
    final result = await Supabase.instance.client
        .rpc(
          'pact_manage_webinars',
          params: {'p_action': action, 'p_data': data},
        )
        .timeout(const Duration(seconds: 20));
    return Map<String, dynamic>.from(result as Map);
  }
}
