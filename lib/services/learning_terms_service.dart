import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/learning_terms_content.dart';

class LearningTermsService {
  static const _table = 'learning_terms_acknowledgments';

  static Future<bool> acknowledged(String userId) async {
    final record = await Supabase.instance.client
        .from(_table)
        .select('version')
        .eq('user_id', userId)
        .eq('version', learningTermsVersion)
        .maybeSingle();
    return record != null;
  }

  static Future<void> acknowledge(String userId) async {
    await Supabase.instance.client
        .from(_table)
        .upsert(
          {'user_id': userId, 'version': learningTermsVersion},
          onConflict: 'user_id,version',
          ignoreDuplicates: true,
        );
  }
}
