import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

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
  final _scanner = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  String? _eventId;
  bool _busy = false;
  bool _scanning = false;
  bool _handlingCode = false;
  String? _error;
  Map<String, dynamic>? _lastResult;
  final List<String> _recent = [];

  @override
  void dispose() {
    _scanner.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handlingCode || _busy) return;
    String? code;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        code = value;
        break;
      }
    }
    if (code == null) return;

    _handlingCode = true;
    _code.text = code;
    await _scanner.stop();
    if (mounted) setState(() => _scanning = false);
    await _submit();
    _handlingCode = false;
  }

  Future<void> _openScanner() async {
    setState(() {
      _scanning = true;
      _error = null;
    });
  }

  Future<void> _closeScanner() async {
    await _scanner.stop();
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _submit() async {
    if (_eventId == null) {
      setState(() => _error = 'Select an event first.');
      return;
    }
    final code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter or scan the ticket code.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _lastResult = null;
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
      setState(() => _error = error.message);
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
                  'Scan a ticket QR code or enter its code manually.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InputDecorator(
                          decoration: const InputDecoration(labelText: 'Event'),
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
                        if (_scanning)
                          _ScannerView(
                            scanner: _scanner,
                            onDetect: _onDetect,
                            onClose: _closeScanner,
                            onTorch: () => _scanner.toggleTorch(),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _openScanner,
                            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                            label: const Text('Scan QR code with camera'),
                          ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _code,
                          onSubmitted: (_) => _submit(),
                          decoration: const InputDecoration(
                            labelText: 'Ticket code',
                            hintText: 'Paste or scan the ticket UUID',
                            prefixIcon: Icon(
                              Icons.confirmation_number_outlined,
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
                          _MessageBox(
                            icon: Icons.error_outline_rounded,
                            color: AppColors.danger,
                            soft: const Color(0xFFFDECEC),
                            title: _error!,
                          ),
                        ],
                        if (_lastResult != null) ...[
                          const SizedBox(height: 14),
                          _MessageBox(
                            icon: Icons.check_circle_rounded,
                            color: const Color(0xFF0E9F6E),
                            soft: AppColors.mintSoft,
                            title:
                                'Checked in: ${_lastResult!['attendee_name']}',
                            subtitle:
                                _lastResult!['attendee_email'] as String? ?? '',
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

class _ScannerView extends StatelessWidget {
  const _ScannerView({
    required this.scanner,
    required this.onDetect,
    required this.onClose,
    required this.onTorch,
  });

  final MobileScannerController scanner;
  final void Function(BarcodeCapture) onDetect;
  final VoidCallback onClose;
  final VoidCallback onTorch;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 260,
        child: Stack(
          children: [
            MobileScanner(
              controller: scanner,
              onDetect: onDetect,
              errorBuilder: (context, error) => ColoredBox(
                color: AppColors.navy,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      error.errorCode == MobileScannerErrorCode.permissionDenied
                          ? 'Camera permission denied. Allow it in your device settings, or enter the ticket code manually.'
                          : 'Camera not available on this device. Enter the ticket code manually.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, height: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  _ScannerAction(
                    icon: Icons.flashlight_on_rounded,
                    onPressed: onTorch,
                  ),
                  const SizedBox(width: 8),
                  _ScannerAction(
                    icon: Icons.close_rounded,
                    onPressed: onClose,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'Point the camera at the ticket QR code',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerAction extends StatelessWidget {
  const _ScannerAction({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.icon,
    required this.color,
    required this.soft,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
