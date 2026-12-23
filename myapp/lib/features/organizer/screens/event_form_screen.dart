import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/category_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../events/providers/events_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../clubs/providers/clubs_providers.dart';
import '../providers/organizer_providers.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.eventId});

  final String? eventId;

  bool get isEditing => eventId != null;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _capacity = TextEditingController();
  String _category = 'tech';
  String? _clubId;
  DateTime? _startsAt;
  DateTime? _endsAt;
  bool _saving = false;
  bool _prefilled = false;
  bool _dirty = false;

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  /// Club used for a new event: explicit choice, the organizer's club, or the
  /// first available club.
  String? _resolveClubId() {
    final clubs = ref.read(clubsProvider).value ?? const [];
    return _clubId ??
        ref.read(authControllerProvider).user?.clubId ??
        (clubs.isEmpty ? null : clubs.first.id);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(BuildContext context, DateTime? initial) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (date == null || !context.mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial ?? now),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startsAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a start date and time.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final capacity = _capacity.text.trim().isEmpty
          ? null
          : int.tryParse(_capacity.text.trim());

      final body = <String, dynamic>{
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'category': _category,
        'location': _location.text.trim(),
        'starts_at': _startsAt!.toUtc().toIso8601String(),
        'ends_at': ?_endsAt?.toUtc().toIso8601String(),
        'capacity': ?capacity,
        if (!widget.isEditing) 'club_id': _resolveClubId(),
      };

      final repository = ref.read(organizerRepositoryProvider);
      if (widget.isEditing) {
        await repository.update(widget.eventId!, body);
        ref.invalidate(eventDetailsProvider(widget.eventId!));
      } else {
        await repository.create(body);
      }
      ref.invalidate(organizerEventsProvider);
      ref.invalidate(eventsProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isEditing ? 'Event updated.' : 'Event created.'),
        ),
      );
      context.go('/organizer/events');
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clubs = ref.watch(clubsProvider).value ?? const [];
    final selectedClubId = _resolveClubId();

    if (widget.isEditing) {
      final details = ref.watch(eventDetailsProvider(widget.eventId!));
      final event = details.value;
      if (event != null && !_prefilled) {
        _prefilled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _title.text = event.title;
            _description.text = event.description;
            _location.text = event.location;
            _capacity.text = event.capacity?.toString() ?? '';
            _category = event.category;
            _startsAt = event.startsAt.toLocal();
            _endsAt = event.endsAt?.toLocal();
          });
        });
      }
    }

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final discard = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('You have unsaved changes to this event.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (discard == true && context.mounted) {
          context.go('/organizer/events');
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isEditing ? 'Edit Event' : 'Create Event',
                  style: theme.textTheme.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isEditing
                      ? 'Update the details of your event.'
                      : 'Publish a new event for your club.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _title,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Event title',
                              hintText: 'e.g. Intro to Flutter Workshop',
                            ),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                    ? 'Title is required'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _description,
                            onChanged: (_) => _markDirty(),
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              alignLabelWithHint: true,
                            ),
                          ),
                          const SizedBox(height: 14),
                          InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _category,
                                isExpanded: true,
                                isDense: true,
                                items: [
                                  for (final category in CategoryStyle.all)
                                    DropdownMenuItem(
                                      value: category,
                                      child: Text(CategoryStyle.of(category).label),
                                    ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _category = value);
                                    _markDirty();
                                  }
                                },
                              ),
                            ),
                          ),
                          if (!widget.isEditing) ...[
                            const SizedBox(height: 14),
                            InputDecorator(
                              decoration: const InputDecoration(labelText: 'Club'),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: clubs.any(
                                    (club) => club.id == selectedClubId,
                                  )
                                      ? selectedClubId
                                      : null,
                                  isExpanded: true,
                                  isDense: true,
                                  hint: const Text('Select a club'),
                                  items: [
                                    for (final club in clubs)
                                      DropdownMenuItem(
                                        value: club.id,
                                        child: Text(
                                          club.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (value) {
                                    setState(() => _clubId = value);
                                    _markDirty();
                                  },
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _location,
                            onChanged: (_) => _markDirty(),
                            decoration: const InputDecoration(
                              labelText: 'Location',
                              hintText: 'e.g. Engineering Hall 204',
                              prefixIcon: Icon(Icons.place_outlined, size: 20),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _DateTimeField(
                                  label: 'Starts',
                                  value: _startsAt,
                                  onTap: () async {
                                    final picked =
                                        await _pickDateTime(context, _startsAt);
                                    if (picked != null) {
                                      setState(() => _startsAt = picked);
                                      _markDirty();
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DateTimeField(
                                  label: 'Ends (optional)',
                                  value: _endsAt,
                                  onTap: () async {
                                    final picked =
                                        await _pickDateTime(context, _endsAt);
                                    if (picked != null) {
                                      setState(() => _endsAt = picked);
                                      _markDirty();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _capacity,
                            onChanged: (_) => _markDirty(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Capacity (optional)',
                              hintText: 'Leave empty for unlimited',
                              prefixIcon: Icon(Icons.groups_outlined, size: 20),
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) return null;
                              final parsed = int.tryParse(text);
                              if (parsed == null || parsed <= 0) {
                                return 'Capacity must be a positive number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cancel = SecondaryButton(
                                label: 'Cancel',
                                expand: constraints.maxWidth < 460,
                                onPressed: () =>
                                    context.go('/organizer/events'),
                              );
                              final save = PrimaryButton(
                                label: widget.isEditing
                                    ? 'Save changes'
                                    : 'Create event',
                                icon: widget.isEditing
                                    ? Icons.save_outlined
                                    : Icons.add_rounded,
                                loading: _saving,
                                expand: constraints.maxWidth < 460,
                                onPressed: _submit,
                              );

                              if (constraints.maxWidth < 460) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    save,
                                    const SizedBox(height: 8),
                                    cancel,
                                  ],
                                );
                              }
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  cancel,
                                  const SizedBox(width: 12),
                                  save,
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_month_rounded, size: 20),
        ),
        child: Text(
          value == null ? 'Select date & time' : formatEventDate(value!),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: value == null ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
