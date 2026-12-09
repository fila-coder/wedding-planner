import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/ethiopian_cities.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/religion.dart';
import '../../domain/models/wedding_type.dart';
import '../providers/wedding_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Form to create the couple's wedding profile.
class CreateWeddingScreen extends ConsumerStatefulWidget {
  const CreateWeddingScreen({super.key});

  @override
  ConsumerState<CreateWeddingScreen> createState() =>
      _CreateWeddingScreenState();
}

class _CreateWeddingScreenState extends ConsumerState<CreateWeddingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brideController = TextEditingController();
  final _groomController = TextEditingController();
  final _venueController = TextEditingController();
  final _guestsController = TextEditingController();
  final _budgetController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _weddingDate;
  WeddingType _weddingType = WeddingType.hotelVenue;
  Religion? _religion;
  String? _city;

  @override
  void dispose() {
    _brideController.dispose();
    _groomController.dispose();
    _venueController.dispose();
    _guestsController.dispose();
    _budgetController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _weddingDate ?? now.add(const Duration(days: 180)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _weddingDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_weddingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).validationDateRequired)),
      );
      return;
    }
    if (_city == null || _city!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).validationCityRequired)),
      );
      return;
    }
    if (_weddingType == WeddingType.churchReligious && _religion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).validationReligionRequired),
        ),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      context.goNamed('login');
      return;
    }

    final guests = int.tryParse(_guestsController.text.trim()) ?? 0;
    final budget = double.tryParse(
          _budgetController.text.trim().replaceAll(',', ''),
        ) ??
        0;

    final success = await ref.read(weddingControllerProvider.notifier).createWedding(
          ownerId: user.uid,
          brideName: _brideController.text,
          groomName: _groomController.text,
          weddingDate: _weddingDate!,
          weddingType: _weddingType,
          religion: _religion,
          city: _city!,
          venueName: _venueController.text,
          expectedGuests: guests,
          totalBudgetEtb: budget,
          contactPhone: _phoneController.text,
        );

    if (!mounted) return;

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).weddingCreatedSuccess)),
      );
      context.goNamed('dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final action = ref.watch(weddingControllerProvider);
    final dateFormat = DateFormat.yMMMMd();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createWeddingTitle),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            children: [
              Text(
                l10n.createWeddingSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _brideController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.brideName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationBrideRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _groomController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.groomName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationGroomRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.weddingDate),
                subtitle: Text(
                  _weddingDate == null
                      ? l10n.selectDate
                      : dateFormat.format(_weddingDate!),
                ),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              Text(l10n.weddingType, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<WeddingType>(
                segments: [
                  ButtonSegment(
                    value: WeddingType.hotelVenue,
                    label: Text(l10n.weddingTypeHotel),
                    icon: const Icon(Icons.hotel_outlined),
                  ),
                  ButtonSegment(
                    value: WeddingType.churchReligious,
                    label: Text(l10n.weddingTypeChurch),
                    icon: const Icon(Icons.church),
                  ),
                ],
                selected: {_weddingType},
                onSelectionChanged: (set) {
                  setState(() {
                    _weddingType = set.first;
                    if (_weddingType != WeddingType.churchReligious) {
                      _religion = null;
                    }
                  });
                },
              ),
              if (_weddingType == WeddingType.churchReligious) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<Religion>(
                  value: _religion,
                  decoration: InputDecoration(
                    labelText: l10n.religion,
                    prefixIcon: const Icon(Icons.menu_book_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: Religion.orthodox,
                      child: Text(l10n.religionOrthodox),
                    ),
                    DropdownMenuItem(
                      value: Religion.protestant,
                      child: Text(l10n.religionProtestant),
                    ),
                    DropdownMenuItem(
                      value: Religion.islamic,
                      child: Text(l10n.religionIslamic),
                    ),
                    DropdownMenuItem(
                      value: Religion.other,
                      child: Text(l10n.religionOther),
                    ),
                  ],
                  onChanged: (v) => setState(() => _religion = v),
                ),
              ],
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _city,
                decoration: InputDecoration(
                  labelText: l10n.city,
                  prefixIcon: const Icon(Icons.location_city_outlined),
                ),
                items: EthiopianCities.all
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _city = v),
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.validationCityRequired;
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _venueController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.venueOptional,
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _guestsController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.expectedGuests,
                  prefixIcon: const Icon(Icons.groups_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationGuestsRequired;
                  }
                  final n = int.tryParse(v);
                  if (n == null || n < 1) {
                    return l10n.validationGuestsInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _budgetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.totalBudgetEtb,
                  prefixIcon: const Icon(Icons.payments_outlined),
                  suffixText: 'ETB',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationBudgetRequired;
                  }
                  final n = double.tryParse(v.replaceAll(',', ''));
                  if (n == null || n <= 0) {
                    return l10n.validationBudgetInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.contactPhoneOptional,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              if (action.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.weddingCreateError,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: action.isLoading ? null : _submit,
                child: action.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.createWeddingButton),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
