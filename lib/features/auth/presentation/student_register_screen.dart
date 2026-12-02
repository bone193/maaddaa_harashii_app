import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/academic_level_model.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/kebele_model.dart';
import '../../../core/models/village_model.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/location_service.dart';
import '../services/supabase_auth_service.dart';
import '../../home/presentation/main_navigation_screen.dart';
import 'welcome_gateway_screen.dart';

class StudentRegisterScreen extends StatefulWidget {
  const StudentRegisterScreen({super.key});

  @override
  State<StudentRegisterScreen> createState() => _StudentRegisterScreenState();
}

class _StudentRegisterScreenState extends State<StudentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationService = LocationService();

  // Form Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  // Password visibility
  bool _obscurePass = true;
  bool _obscureConfirmPass = true;

  // Selected Database Entities
  AcademicLevelModel? _selectedLevel;
  AcademicYearModel? _selectedAcademicYear;
  KebeleModel? _selectedKebele;
  VillageModel? _selectedVillage;
  String? _selectedGender;

  // Data Lists from Backend
  List<AcademicLevelModel> _academicLevels = [];
  List<AcademicYearModel> _academicYears = [];
  List<KebeleModel> _kebeles = [];
  List<VillageModel> _villages = [];

  // Loading States
  bool _isLoadingData = true;
  bool _isLoadingVillages = false;
  bool _isSubmitting = false;
  String? _dataLoadError;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  /// Loads admin-managed Academic Levels and Kebeles from Supabase
  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingData = true;
      _dataLoadError = null;
    });

    try {
      final results = await Future.wait([
        _locationService.getActiveAcademicLevels(),
        _locationService.getActiveAcademicYears(),
        _locationService.getActiveKebeles(),
      ]);

      if (mounted) {
        setState(() {
          _academicLevels = results[0] as List<AcademicLevelModel>;
          _academicYears = results[1] as List<AcademicYearModel>;
          _kebeles = results[2] as List<KebeleModel>;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _dataLoadError = 'Odeeffannoo fe\'uun hin danda\'amne: $e';
          _isLoadingData = false;
        });
      }
    }
  }

  /// CRITICAL REQUIREMENT: Dependent Village Dropdown
  /// When a Kebele is selected, load only the villages for that Kebele.
  /// If Kebele changes, clear the previously selected village immediately.
  Future<void> _onKebeleChanged(KebeleModel? newKebele) async {
    if (newKebele == _selectedKebele) return;

    setState(() {
      _selectedKebele = newKebele;
      // Immediately clear previously selected village
      _selectedVillage = null;
      _villages = [];
      _isLoadingVillages = newKebele != null;
    });

    if (newKebele == null) return;

    try {
      final loadedVillages = await _locationService.getActiveVillages(
        newKebele.id,
      );

      if (mounted) {
        setState(() {
          _villages = loadedVillages;
          _isLoadingVillages = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingVillages = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mandhee fe\'uun hin danda\'amne: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  /// Form Submission with full validation and backend profile creation
  Future<void> _onSubmit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 1. Password confirmation check
    if (_passController.text != _confirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jechi icchiitii lamaan wal hin simne!'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    // 2. Academic Level validation
    if (_selectedLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maaloo sadarkaa barnootaa filadhaa.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    if (_selectedAcademicYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maaloo bara barnootaa filadhaa.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    // 3. Kebele validation
    if (_selectedKebele == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maaloo ganda keessan filadhaa.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    // 4. Village validation (Must belong to selected kebele)
    if (_selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maaloo mandhee / qubsuma keessan filadhaa.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    final authProv = context.read<AuthProvider>();
    setState(() => _isSubmitting = true);
    try {
      final success = await authProv.registerStudentWithProfile(
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        password: _passController.text.trim(),
        gender: _selectedGender!,
        academicLevelId: _selectedLevel!.id,
        academicYearId: _selectedAcademicYear!.id,
        kebeleId: _selectedKebele!.id,
        villageId: _selectedVillage!.id,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Baga nagaan dhuftan! Galmeen keessan milkaa\'inaan xumurameera.',
            ),
            backgroundColor: Color(0xFF0D3823),
            duration: Duration(seconds: 2),
          ),
        );

        // Navigate to main application navigation screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          (route) => false,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0D3823),
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  void _handleBackNavigation(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeGatewayScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackNavigation(context);
      },
      child: Theme(
        data: AppTheme.lightTheme,
        child: Directionality(
          textDirection: langProv.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBg(context),
            appBar: AppBar(
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => _handleBackNavigation(context),
              ),
              title: Text(
                loc.translate('registerStudentTitle'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          body: SafeArea(
            child: _isLoadingData
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF0D3823)),
                        SizedBox(height: 16),
                        Text(
                          'Odeeffannoo bakka fi sadarkaa fe\'aa jira...',
                          style: TextStyle(
                            color: AppColors.textSecondary(context),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : _dataLoadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 48,
                            color: Color(0xFFDC2626),
                          ),
                          SizedBox(height: 12),
                          Text(
                            _dataLoadError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary(context),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D3823),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Deebisaa Yaalaa'),
                            onPressed: _loadInitialData,
                          ),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Supabase Status Indicator
                          if (SupabaseConfig.demoDataEnabled &&
                              !SupabaseConfig.isBackendReady)
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBg(context),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFFDE68A),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.storage_rounded,
                                    color: Color(0xFFD97706),
                                    size: 20,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Development-only sample data. Registration requires the configured Supabase backend.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF92400E),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Error Banner from Authentication / Database
                          if (authProv.errorMessage != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: Color(0xFFDC2626),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      authProv.errorMessage!,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFFDC2626),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: Color(0xFFDC2626),
                                    ),
                                    onPressed: () => authProv.clearError(),
                                  ),
                                ],
                              ),
                            ),

                          // ====================================================
                          // 1. PERSONAL INFORMATION
                          // ====================================================
                          _buildSectionHeader(
                            loc.translate('personalDetailsHeader'),
                          ),

                          // Full Name
                          AppTextField(
                            controller: _nameController,
                            label: loc.translate('fullNameHint'),
                            hintText: 'Maqaa keessan guutuu galchaa',
                            prefixIcon: Icons.person_outline_rounded,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return loc.translate('requiredError');
                              }
                              if (val.trim().split(' ').length < 2) {
                                return 'Maaloo maqaa fi maqaa abbaa galchaa.';
                              }
                              return null;
                            },
                          ),

                          // Temporary development email field until SMS Auth
                          // is configured in the hosted Supabase project.
                          AppTextField(
                            controller: _phoneController,
                            label: 'Imeelii',
                            hintText: 'maqaa@example.com',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return loc.translate('requiredError');
                              }
                              if (!SupabaseAuthService.isValidEmail(val)) {
                                return 'Imeelii sirrii galchaa.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _selectedGender,
                            decoration: InputDecoration(
                              labelText: 'Saala (Gender)',
                              prefixIcon: const Icon(Icons.wc_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'male',
                                child: Text('Dhiira (Male)'),
                              ),
                              DropdownMenuItem(
                                value: 'female',
                                child: Text('Dubartii (Female)'),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _selectedGender = value),
                            validator: (value) => value == null
                                ? loc.translate('requiredError')
                                : null,
                          ),

                          // ====================================================
                          // 2. ACADEMIC LEVEL DROPDOWN (Admin-managed from DB)
                          // ====================================================
                          _buildSectionHeader(
                            loc.translate('academicLevelHeader'),
                          ),

                          AppDropdown<AcademicLevelModel>(
                            label: loc.translate('academicLevelHint'),
                            hintText: 'Sadarkaa barnootaa filadhu...',
                            prefixIcon: Icons.school_outlined,
                            value: _selectedLevel,
                            items: _academicLevels,
                            itemLabelBuilder: (level) => level.name,
                            emptyMessage:
                                'Sadarkaan barnootaa baname hin jiru.',
                            onChanged: (val) =>
                                setState(() => _selectedLevel = val),
                            validator: (val) => val == null
                                ? loc.translate('requiredError')
                                : null,
                          ),

                          _buildSectionHeader('Bara Barnootaa'),
                          AppDropdown<AcademicYearModel>(
                            label: 'Bara Barnootaa',
                            hintText: 'Bara barnootaa filadhu...',
                            prefixIcon: Icons.calendar_month_outlined,
                            value: _selectedAcademicYear,
                            items: _academicYears,
                            itemLabelBuilder: (year) => year.name,
                            emptyMessage: 'Bara barnootaa baname hin jiru.',
                            onChanged: (value) =>
                                setState(() => _selectedAcademicYear = value),
                            validator: (value) => value == null
                                ? loc.translate('requiredError')
                                : null,
                          ),

                          // ====================================================
                          // 3. LOCATION HIERARCHY (Dependent Kebele & Village)
                          // ====================================================
                          _buildSectionHeader(
                            loc.translate('locationDetailsHeader'),
                          ),

                          // Kebele Dropdown (Admin-managed from DB)
                          AppDropdown<KebeleModel>(
                            label: 'Ganda Filadhu (Select Kebele)',
                            hintText: 'Ganda/Kebele keessan filadhaa...',
                            prefixIcon: Icons.apartment_rounded,
                            value: _selectedKebele,
                            items: _kebeles,
                            itemLabelBuilder: (k) => k.name,
                            emptyMessage: 'Gandi galmaa\'e hin jiru.',
                            onChanged: _onKebeleChanged,
                            validator: (val) => val == null
                                ? loc.translate('requiredError')
                                : null,
                          ),

                          // Dependent Village Dropdown
                          // RULE: Disabled until Kebele is selected!
                          // Loads ONLY villages belonging to selected Kebele.
                          AppDropdown<VillageModel>(
                            label: 'Mandhee / Qubsuma (Select Village)',
                            hintText: 'Mandhee keessan filadhaa...',
                            disabledHint: 'Dursa Ganda/Kebele filadhaa (Select Kebele first)...',
                            prefixIcon: Icons.home_work_outlined,
                            value: _selectedVillage,
                            items: _villages,
                            isEnabled: _selectedKebele != null,
                            isLoading: _isLoadingVillages,
                            emptyMessage: 'Ganda kanaan mandheen galmaa\'e hin jiru (No villages available for this Kebele).',
                            itemLabelBuilder: (v) => v.name,
                            onChanged: (val) =>
                                setState(() => _selectedVillage = val),
                            validator: (val) {
                              if (_selectedKebele == null) return null;
                              if (val == null && _villages.isNotEmpty) {
                                return loc.translate('requiredError');
                              }
                              return null;
                            },
                          ),

                          // ====================================================
                          // 4. SECURITY & PASSWORDS
                          // ====================================================
                          _buildSectionHeader(loc.translate('securityHeader')),

                          // Password
                          AppTextField(
                            controller: _passController,
                            label: loc.translate('passwordHint'),
                            hintText: '••••••••',
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            obscureText: _obscurePass,
                            onToggleObscure: () =>
                                setState(() => _obscurePass = !_obscurePass),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return loc.translate('requiredError');
                              }
                              if (val.length < 6) {
                                return 'Jechi icchiitii yoo xiqqaate herrega 6 qabaachuu qaba.';
                              }
                              return null;
                            },
                          ),

                          // Confirm Password
                          AppTextField(
                            controller: _confirmPassController,
                            label: loc.translate('confirmPasswordHint'),
                            hintText: '••••••••',
                            prefixIcon: Icons.lock_reset_rounded,
                            isPassword: true,
                            obscureText: _obscureConfirmPass,
                            onToggleObscure: () => setState(
                              () => _obscureConfirmPass = !_obscureConfirmPass,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return loc.translate('requiredError');
                              }
                              if (val != _passController.text) {
                                return loc.translate('passwordMismatchError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 12),

                          // Complete Registration Button
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0D3823),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 1,
                              ),
                              onPressed: authProv.isLoading || _isSubmitting
                                  ? null
                                  : _onSubmit,
                              child: authProv.isLoading || _isSubmitting
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      loc.translate('completeRegistrationBtn'),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}
}
