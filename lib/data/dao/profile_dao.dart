import 'package:aove360/data/models/entities/profile_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileDao {
  ProfileDao({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<BaseResult<ProfileModel?>> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const BaseResultError("No hay usuario autenticado");
    }

    return getProfileById(user.id);
  }

  Future<BaseResult<ProfileModel?>> getProfileById(String userId) async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (data == null) {
        return const BaseResultSuccess(null);
      }

      return BaseResultSuccess(ProfileModel.fromJson(data));
    } catch (e) {
      return const BaseResultError("Error obteniendo perfil");
    }
  }
}
