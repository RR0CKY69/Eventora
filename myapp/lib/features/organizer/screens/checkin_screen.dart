import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../providers/organizer_providers.dart';

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  final _code = TextEditingController();
  String? _eventId;
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _lastResult;
  final List<String> _recent = [];

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_eventId == null) {
      setState(() => _error = 'Select an event first.');
      return;
    }
    final code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter or paste the ticket code.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(organizerRepositoryProvider)
          .checkIn(_eventId!, code);
      ref.invalidate(organizerEventsProvider);
      ref.invalidate(attendeesProvider(_eventId!));
      if (!mounted) return;
      setState(() {
        _lastResult = result;
        _recent.insert(0, result['attendee_name'] as String? ?? 'Attendee');
        if (_recent.length > 5) _recent.removeLast();
        _code.clear();
      });
    } on ApiException catch (error) {
      setState(() {
        _error = error.message;
        _lastResult = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = ref.watch(organizerEventsProvider).value ?? const [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Check-in', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 4),
                Text(
                  'Validate a ticket QR code for one of your events.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Event',
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _eventId,
                              isExpanded: true,
                              isDense: true,
                              hint: const Text('Select an event'),
                              items: [
                                for (final event in events)
                                  DropdownMenuItem(
                                    value: event.id,
                                    child: Text(
                                      event.title,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _eventId = value),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _code,
                          onSubmitted: (_) => _submit(),
                          decoration: const InputDecoration(
                            labelText: 'Ticket code',
                            hintText: 'Paste or scan the ticket UUID',
                            prefixIcon: Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Validate ticket',
                          icon: Icons.check_circle_outline_rounded,
                          loading: _busy,
                          expand: true,
                          onPressed: _submit,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDECEC),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  size: 18,
                                  color: AppColors.danger,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_lastResult != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 22,
                                  color: Color(0xFF0E9F6E),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Checked in: ${_lastResult!['attendee_name']}',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          color: const Color(0xFF0E9F6E),
                                        ),
                                      ),
                                      Text(
                                        _lastResult!['attendee_email']
                                                as String? ??
                                            '',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_recent.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Recent check-ins',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final name in _recent)
                                Chip(
                                  avatar: const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Color(0xFF0E9F6E),
                                  ),
                                  label: Text(name),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (events.isEmpty) ...[
                  const SizedBox(height: 16),
                  const EmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'No events to check in for',
                    message: 'Create an event first, then come back here.',
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
