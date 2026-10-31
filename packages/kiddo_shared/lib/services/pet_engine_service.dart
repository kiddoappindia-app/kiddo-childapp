import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/pet_v2.dart';

class PetEngineService {
  Future<List<PetType>> getPetTypes({String? category, String? rarity}) async {
    final params = <String, String>{};
    if (category != null) params['category'] = category;
    if (rarity != null) params['rarity'] = rarity;
    final query = params.isNotEmpty ? '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}' : '';
    final data = await ApiService.get('${Endpoints.petsTypes}$query');
    return (data as List).map((p) => PetType.fromJson(p)).toList();
  }

  Future<List<PetV2>> getMyPets() async {
    final data = await ApiService.get(Endpoints.pets);
    return (data as List).map((p) => PetV2.fromJson(p)).toList();
  }

  Future<PetV2> createPet(String petTypeId, String name) async {
    final data = await ApiService.post(Endpoints.pets, body: {'petTypeId': petTypeId, 'name': name});
    return PetV2.fromJson(data);
  }

  Future<PetV2> feedPet(String petId) async {
    final data = await ApiService.post('${Endpoints.petsById(petId)}/feed');
    return PetV2.fromJson(data);
  }

  Future<PetV2> playWithPet(String petId) async {
    final data = await ApiService.post('${Endpoints.petsById(petId)}/play');
    return PetV2.fromJson(data);
  }

  Future<PetV2> sleepPet(String petId) async {
    final data = await ApiService.post('${Endpoints.petsById(petId)}/sleep');
    return PetV2.fromJson(data);
  }

  Future<PetV2> cleanPet(String petId) async {
    final data = await ApiService.post('${Endpoints.petsById(petId)}/clean');
    return PetV2.fromJson(data);
  }

  Future<PetV2> renamePet(String petId, String name) async {
    final data = await ApiService.patch('${Endpoints.petsById(petId)}/rename', body: {'name': name});
    return PetV2.fromJson(data);
  }

  Future<void> releasePet(String petId) async {
    await ApiService.delete(Endpoints.petsById(petId));
  }

  Future<Map<String, dynamic>> getPetStats() async {
    final data = await ApiService.get(Endpoints.petsStats);
    return data;
  }
}
