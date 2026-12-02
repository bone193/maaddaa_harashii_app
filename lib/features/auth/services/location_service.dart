import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/academic_level_model.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/kebele_model.dart';
import '../../../core/models/village_model.dart';

class LocationService {
  SupabaseClient? get _client => SupabaseConfig.client;

  /// Fetches only administrator-activated Kebeles.
  /// Demo locations are available only when explicitly enabled for local work.
  Future<List<KebeleModel>> getActiveKebeles() async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final response = await client
            .from('kebeles')
            .select()
            .eq('is_active', true)
            .order('name');
        return (response as List<dynamic>)
            .map((e) => KebeleModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint(
          '⚠️ [LocationService] Failed to load kebeles from Supabase: $e',
        );
        rethrow;
      }
    }
    return SupabaseConfig.demoDataEnabled ? _fallbackKebeles : [];
  }

  /// Fetches only administrator-activated Villages belonging strictly to [kebeleId].
  /// Never loads villages from another kebele.
  Future<List<VillageModel>> getActiveVillages(String kebeleId) async {
    if (kebeleId.isEmpty) return [];
    final client = _client;

    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final response = await client
            .from('villages')
            .select()
            .eq('kebele_id', kebeleId)
            .eq('is_active', true)
            .order('name');
        return (response as List<dynamic>)
            .map((e) => VillageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint(
          '⚠️ [LocationService] Failed to load villages from Supabase: $e',
        );
        rethrow;
      }
    }

    return SupabaseConfig.demoDataEnabled
        ? _fallbackVillages
              .where((v) => v.kebeleId == kebeleId && v.isActive)
              .toList()
        : [];
  }

  /// Fetches all active villages for administrative audience selection.
  Future<List<VillageModel>> getAllActiveVillages() async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final response = await client
            .from('villages')
            .select()
            .eq('is_active', true)
            .order('name');
        return (response as List<dynamic>)
            .map((e) => VillageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint(
          '⚠️ [LocationService] Failed to load active villages: $e',
        );
        rethrow;
      }
    }
    return SupabaseConfig.demoDataEnabled
        ? _fallbackVillages.where((village) => village.isActive).toList()
        : [];
  }

  /// Fetches only administrator-activated Academic Levels.
  Future<List<AcademicLevelModel>> getActiveAcademicLevels() async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final response = await client
            .from('academic_levels')
            .select()
            .eq('is_active', true)
            .order('display_order');
        return (response as List<dynamic>)
            .map((e) => AcademicLevelModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint(
          '⚠️ [LocationService] Failed to load academic levels from Supabase: $e',
        );
        rethrow;
      }
    }
    return SupabaseConfig.demoDataEnabled ? _fallbackLevels : [];
  }

  Future<List<AcademicYearModel>> getActiveAcademicYears() async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final response = await client
            .from('academic_years')
            .select()
            .eq('is_active', true)
            .order('start_date', ascending: false);
        return (response as List<dynamic>)
            .map((e) => AcademicYearModel.fromJson(e as Map<String, dynamic>))
            .where((year) => year.hasValidDateRange)
            .toList();
      } catch (e) {
        debugPrint('[LocationService] Failed to load academic years: $e');
        rethrow;
      }
    }
    return SupabaseConfig.demoDataEnabled ? _fallbackAcademicYears : [];
  }

  // --- Fallback Starter Data (used before Supabase credentials are inserted or offline) ---
  static const List<KebeleModel> _fallbackKebeles = [
    KebeleModel(
      id: 'a0000000-0000-0000-0000-000000000001',
      name: 'Ganda 01 (Tuula Magaalaa)',
      isActive: true,
    ),
    KebeleModel(
      id: 'a0000000-0000-0000-0000-000000000002',
      name: 'Ganda 02 (Baha Tuula)',
      isActive: true,
    ),
    KebeleModel(
      id: 'a0000000-0000-0000-0000-000000000003',
      name: 'Ganda 03 (Dhiha Tuula)',
      isActive: true,
    ),
    KebeleModel(
      id: 'a0000000-0000-0000-0000-000000000004',
      name: 'Ganda Biyya Alaa (Diaspora & International)',
      isActive: true,
    ),
  ];

  static const List<VillageModel> _fallbackVillages = [
    VillageModel(
      id: 'v001',
      kebeleId: 'a0000000-0000-0000-0000-000000000001',
      name: 'Mandhee Masjiida Guddaa (Central)',
      isActive: true,
    ),
    VillageModel(
      id: 'v002',
      kebeleId: 'a0000000-0000-0000-0000-000000000001',
      name: 'Mandhee Maddaa Haraashii',
      isActive: true,
    ),
    VillageModel(
      id: 'v003',
      kebeleId: 'a0000000-0000-0000-0000-000000000001',
      name: 'Mandhee Qubsuma 1ffaa',
      isActive: true,
    ),
    VillageModel(
      id: 'v004',
      kebeleId: 'a0000000-0000-0000-0000-000000000002',
      name: 'Mandhee Bahaa A',
      isActive: true,
    ),
    VillageModel(
      id: 'v005',
      kebeleId: 'a0000000-0000-0000-0000-000000000002',
      name: 'Mandhee Bahaa B',
      isActive: true,
    ),
    VillageModel(
      id: 'v006',
      kebeleId: 'a0000000-0000-0000-0000-000000000003',
      name: 'Mandhee Dhihaa 01',
      isActive: true,
    ),
    VillageModel(
      id: 'v007',
      kebeleId: 'a0000000-0000-0000-0000-000000000003',
      name: 'Mandhee Dhihaa 02',
      isActive: true,
    ),
    VillageModel(
      id: 'v008',
      kebeleId: 'a0000000-0000-0000-0000-000000000004',
      name: 'Middle East / Arab Gulf',
      isActive: true,
    ),
    VillageModel(
      id: 'v009',
      kebeleId: 'a0000000-0000-0000-0000-000000000004',
      name: 'North America (USA & Canada)',
      isActive: true,
    ),
    VillageModel(
      id: 'v010',
      kebeleId: 'a0000000-0000-0000-0000-000000000004',
      name: 'Europe & UK',
      isActive: true,
    ),
    VillageModel(
      id: 'v011',
      kebeleId: 'a0000000-0000-0000-0000-000000000004',
      name: 'Other International Locations',
      isActive: true,
    ),
  ];

  static const List<AcademicLevelModel> _fallbackLevels = [
    AcademicLevelModel(
      id: 'lvl1',
      name: 'Sadarkaa 1ffaa - Bu\'uura (Foundation Level)',
      code: 'LEVEL_1',
      displayOrder: 1,
      isActive: true,
    ),
    AcademicLevelModel(
      id: 'lvl2',
      name: 'Sadarkaa 2ffaa - Giddu-galeessa (Intermediate Level)',
      code: 'LEVEL_2',
      displayOrder: 2,
      isActive: true,
    ),
    AcademicLevelModel(
      id: 'lvl3',
      name: 'Sadarkaa 3ffaa - Olaanaa (Advanced Sharia & Hadith)',
      code: 'LEVEL_3',
      displayOrder: 3,
      isActive: true,
    ),
    AcademicLevelModel(
      id: 'lvl4',
      name: 'Waliigala - Barnoota Idilee (General Islamic Learning)',
      code: 'LEVEL_GENERAL',
      displayOrder: 4,
      isActive: true,
    ),
  ];

  static final List<AcademicYearModel> _fallbackAcademicYears = [
    AcademicYearModel(
      id: 'demo-academic-year-2026-2027',
      name: '2026/2027',
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2027, 8, 31),
    ),
  ];
}
