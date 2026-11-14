import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/kebele_model.dart';
import '../../../../core/models/student_profile_model.dart';
import '../../../../core/models/village_model.dart';
import '../../../auth/services/location_service.dart';
import '../../providers/profile_provider.dart';

class LocationChangeRequestDialog extends StatefulWidget {
  final StudentProfileModel profile;

  const LocationChangeRequestDialog({
    super.key,
    required this.profile,
  });

  static Future<void> show(BuildContext context, StudentProfileModel profile) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationChangeRequestDialog(profile: profile),
    );
  }

  @override
  State<LocationChangeRequestDialog> createState() =>
      _LocationChangeRequestDialogState();
}

class _LocationChangeRequestDialogState
    extends State<LocationChangeRequestDialog> {
  final LocationService _locationService = LocationService();
  final TextEditingController _reasonController = TextEditingController();

  List<KebeleModel> _kebeles = [];
  List<VillageModel> _villages = [];
  KebeleModel? _selectedKebele;
  VillageModel? _selectedVillage;

  bool _isLoadingKebeles = true;
  bool _isLoadingVillages = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadKebeles();
  }

  void _loadKebeles() async {
    setState(() => _isLoadingKebeles = true);
    final list = await _locationService.getActiveKebeles();
    if (mounted) {
      setState(() {
        _kebeles = list;
        _isLoadingKebeles = false;
      });
    }
  }

  void _onKebeleSelected(KebeleModel? kebele) async {
    if (kebele == null) return;
    setState(() {
      _selectedKebele = kebele;
      _selectedVillage = null;
      _villages = [];
      _isLoadingVillages = true;
      _errorMessage = null;
    });

    final villages = await _locationService.getActiveVillages(kebele.id);
    if (mounted) {
      setState(() {
        _villages = villages;
        _isLoadingVillages = false;
      });
    }
  }

  void _submitRequest() async {
    if (_selectedKebele == null) {
      setState(() => _errorMessage = 'Maaloo dura Ganda haaraa filadhaa.');
      return;
    }
    if (_selectedVillage == null) {
      setState(() => _errorMessage = 'Maaloo Mandhee haaraa filadhaa.');
      return;
    }
    final reason = _reasonController.text.trim();
    if (reason.length < 5) {
      setState(() => _errorMessage = 'Sababa jijjiirraa gadi fageenyaan barreessaa (yoo xiqqaate jechoota muraasa).');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final success = await context.read<ProfileProvider>().submitLocationChangeRequest(
          oldKebeleId: widget.profile.kebeleId ?? '',
          oldKebeleName: widget.profile.kebeleName ?? 'Ganda Duraanii',
          newKebeleId: _selectedKebele!.id,
          newKebeleName: _selectedKebele!.name,
          oldVillageId: widget.profile.villageId ?? '',
          oldVillageName: widget.profile.villageName ?? 'Mandhee Duraanii',
          newVillageId: _selectedVillage!.id,
          newVillageName: _selectedVillage!.name,
          reason: reason,
        );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Iyyannoon jijjiirraa Gandaa fi Mandhee milkaa\'inaan ergameera! Bulchiinsi ni ilaala.',
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        setState(() => _errorMessage = 'Rakkoon uumameera. Deebisaa yaalaa.');
      }
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top drag bar
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.amberBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.location_city_rounded,
                          color: AppColors.amberGold,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Jijjiirraa Gandaa fi Mandhee',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Current Location display
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bakka Ammaa (Current Location):',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.profile.kebeleName ?? "Ganda hin beekamne"} • ${widget.profile.villageName ?? "Mandhee hin beekamne"}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 1. New Kebele Selector
              const Text(
                '1. Ganda Haaraa Filadhaa (New Kebele):',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 6),
              _isLoadingKebeles
                  ? const Center(child: CircularProgressIndicator())
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<KebeleModel>(
                          isExpanded: true,
                          hint: const Text('Ganda filadhaa...', style: TextStyle(fontSize: 13)),
                          value: _selectedKebele,
                          items: _kebeles.map((k) {
                            return DropdownMenuItem(
                              value: k,
                              child: Text(k.name, style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: _onKebeleSelected,
                        ),
                      ),
                    ),
              const SizedBox(height: 16),

              // 2. Dependent Village Selector
              const Text(
                '2. Mandhee Haaraa Filadhaa (New Village):',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _selectedKebele == null ? const Color(0xFFE2E8F0) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: _isLoadingVillages
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                      )
                    : DropdownButtonHideUnderline(
                        child: DropdownButton<VillageModel>(
                          isExpanded: true,
                          hint: Text(
                            _selectedKebele == null ? 'Dursaa Ganda filadhaa' : 'Mandhee filadhaa...',
                            style: TextStyle(
                              fontSize: 13,
                              color: _selectedKebele == null ? Colors.grey.shade500 : Colors.black87,
                            ),
                          ),
                          value: _selectedVillage,
                          items: _villages.map((v) {
                            return DropdownMenuItem(
                              value: v,
                              child: Text(v.name, style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: _selectedKebele == null
                              ? null
                              : (val) {
                                  setState(() {
                                    _selectedVillage = val;
                                    _errorMessage = null;
                                  });
                                },
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              // 3. Reason for Change Input
              const Text(
                '3. Sababa Jijjiirraa (Reason):',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _reasonController,
                maxLines: 3,
                maxLength: 250,
                decoration: InputDecoration(
                  hintText: 'Fkn: Bakka jireenyaa jijjiirrachuu kootiin kan ka\'e...',
                  hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 4),
                Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
              const SizedBox(height: 16),

              // Submit Action
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submitRequest,
                  icon: _isSubmitting
                      ? const SizedBox()
                      : const Icon(Icons.send_rounded, size: 18),
                  label: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Iyyannoo Ergi (Submit Request)',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
