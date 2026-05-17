import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/attendance_record.dart';
import '../models/attendance_status.dart';
import '../providers/attendance_provider.dart';

/// Mobile-first roster screen used by Center Managers to mark attendance.
///
/// Layout (top -> bottom):
///   1. Date + class summary header
///   2. "Mark All Present" master switch + present/absent counters
///   3. High-contrast list rows (Soft Green = present, Soft Red = absent)
///   4. Floating "Confirm" button - submits the sheet
///
/// When [readOnly] is true (e.g. when a Student views their own attendance
/// feed), all toggles and the submit button are removed.
class AttendanceSheetScreen extends StatelessWidget {
  const AttendanceSheetScreen({
    super.key,
    this.readOnly = false,
  });

  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          if (!readOnly)
            IconButton(
              tooltip: 'Reload roster',
              icon: const Icon(Icons.refresh),
              onPressed: provider.isLoading
                  ? null
                  : () => _reload(context, provider),
            ),
        ],
      ),
      body: _buildBody(context, provider),
      floatingActionButton: readOnly ? null : _SubmitButton(provider: provider),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Future<void> _reload(
    BuildContext context,
    AttendanceProvider provider,
  ) async {
    // Re-fetch using the last loaded classId via the existing date.
    await provider.loadRoster(
      classId: 'current',
      date: provider.date,
    );
  }

  Widget _buildBody(BuildContext context, AttendanceProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.roster.isEmpty) {
      return Center(
        child: Padding(
          padding: AppTheme.pagePadding,
          child: Text(
            provider.errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (provider.roster.isEmpty) {
      return const Center(child: Text('No students in this roster.'));
    }

    return Column(
      children: [
        _SheetHeader(provider: provider, readOnly: readOnly),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(
              top: AppTheme.spaceSm,
              left: AppTheme.spaceMd,
              right: AppTheme.spaceMd,
              bottom: 96, // breathing room for FAB
            ),
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppTheme.spaceSm),
            itemCount: provider.roster.length,
            itemBuilder: (context, i) {
              final record = provider.roster[i];
              return _AttendanceRow(
                record: record,
                readOnly: readOnly,
                onStatusChanged: (s) =>
                    context.read<AttendanceProvider>().setStatus(
                          record.studentId,
                          s,
                        ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// Header: date + summary counters + master "Mark All Present" toggle
// =============================================================================
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.provider, required this.readOnly});

  final AttendanceProvider provider;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final formatted = DateFormat.yMMMMEEEEd().format(provider.date);

    return Padding(
      padding: AppTheme.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            formatted,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Row(
            children: [
              StatusChip(
                label: 'Present ${provider.presentCount}',
                kind: StatusKind.success,
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              StatusChip(
                label: 'Absent ${provider.absentCount}',
                kind: StatusKind.danger,
                icon: Icons.cancel_outlined,
              ),
            ],
          ),
          if (!readOnly) ...[
            const SizedBox(height: AppTheme.spaceSm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark all present'),
              subtitle: const Text('Apply to every student in the roster'),
              value: provider.allPresent,
              onChanged: (v) => context
                  .read<AttendanceProvider>()
                  .markAllPresent(v),
            ),
          ],
        ],
      ),
    );
  }
}

// =============================================================================
// Single attendance row - high contrast tap target
// =============================================================================
class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({
    required this.record,
    required this.onStatusChanged,
    required this.readOnly,
  });

  final AttendanceRecord record;
  final bool readOnly;
  final ValueChanged<AttendanceStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final present = record.status.isPresent;
    final bg = present ? AppTheme.successSurface : AppTheme.dangerSurface;
    final fg = present ? AppTheme.success : AppTheme.danger;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: InkWell(
        onTap: readOnly
            ? null
            : () => onStatusChanged(
                  present
                      ? AttendanceStatus.absent
                      : AttendanceStatus.present,
                ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMd,
            vertical: AppTheme.spaceMd,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: fg.withValues(alpha: 0.18),
                foregroundColor: fg,
                child: Text(_initials(record.studentName)),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.studentName,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID · ${record.studentId}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              // Big touch target checkbox - 48px is the Material minimum.
              if (readOnly)
                StatusChip(
                  label: present ? 'Present' : 'Absent',
                  kind: present ? StatusKind.success : StatusKind.danger,
                  icon: present
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                )
              else
                Checkbox(
                  value: present,
                  activeColor: fg,
                  visualDensity: VisualDensity.comfortable,
                  onChanged: (v) => onStatusChanged(
                    v == true
                        ? AttendanceStatus.present
                        : AttendanceStatus.absent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }
}

// =============================================================================
// Floating confirmation button
// =============================================================================
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.provider});
  final AttendanceProvider provider;

  Future<void> _onPressed(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await context.read<AttendanceProvider>().submit();
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Attendance submitted successfully.'
            : provider.errorMessage ?? 'Failed to submit attendance.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: provider.isSubmitting || provider.roster.isEmpty
          ? null
          : () => _onPressed(context),
      icon: provider.isSubmitting
          ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.check),
      label: const Text('Confirm attendance'),
    );
  }
}
