import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/product.dart';
import '../../data/models/report_submission.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

/// S11 - Report a problem with a product.
///
/// The public API is read-only, so a report is queued on the device with a
/// visible review timeline rather than pretending to submit upstream.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, this.product, this.barcode});

  final Product? product;

  /// Used when there is no product record yet, so the report still carries the
  /// scanned barcode.
  final String? barcode;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _noteController = TextEditingController();
  final _picker = ImagePicker();
  final _photos = <String>[];

  ReportIssue _issue = ReportIssue.wrongStatus;
  bool _submitted = false;
  ReportSubmission? _saved;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _addPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      setState(() => _photos.add(file.path));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not attach that photo.')),
      );
    }
  }

  Future<void> _submit() async {
    final product = widget.product;
    final submission = ReportSubmission(
      barcode: product?.barcode ?? widget.barcode ?? 'unknown',
      productName: product?.name ?? 'Unnamed product',
      issue: _issue,
      note: _noteController.text.trim(),
      submittedAt: DateTime.now(),
      imagePaths: List.of(_photos),
    );
    await ref.read(reportsProvider.notifier).submit(submission);
    Haptics.medium();
    if (!mounted) return;
    setState(() {
      _saved = submission;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (_submitted && _saved != null) {
      return _ConfirmationView(
        report: _saved!,
        onDone: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/scan');
          }
        },
      );
    }

    final text = Theme.of(context).textTheme;
    final product = widget.product;
    final canSubmit =
        _noteController.text.trim().isNotEmpty || _photos.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report a problem'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/scan'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: [
          if (product != null)
            SectionCard(
              child: Row(
                children: [
                  ProductThumb(imageUrl: product.imageSmallUrl, size: 52),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: text.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (product.brand != null &&
                                product.brand!.isNotEmpty)
                              product.brand,
                            product.barcode,
                          ].whereType<String>().join(' \u00b7 '),
                          style: text.labelMedium?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            SectionCard(
              child: Row(
                children: [
                  Icon(Icons.qr_code_2, color: c.muted),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      widget.barcode == null
                          ? 'No product attached to this report.'
                          : 'Barcode ${widget.barcode}',
                      style: text.bodyMedium?.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.xl),
          SectionHeading(title: 'What is wrong?'),
          SectionCard(
            child: RadioGroup<ReportIssue>(
              groupValue: _issue,
              onChanged: (value) {
                if (value != null) setState(() => _issue = value);
              },
              child: Column(
                children: [
                  for (var i = 0; i < ReportIssue.values.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    RadioListTile<ReportIssue>(
                      contentPadding: EdgeInsets.zero,
                      value: ReportIssue.values[i],
                      title: Text(
                        ReportIssue.values[i].label,
                        style: text.bodyLarge,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          SectionHeading(title: 'Add detail'),
          TextField(
            controller: _noteController,
            minLines: 4,
            maxLines: 8,
            maxLength: 600,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText:
                  'What did you see on the packaging? Mention the ingredient '
                  'or certification mark.',
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          SectionHeading(title: 'Photos'),
          if (_photos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final path in _photos)
                    _PhotoChip(
                      path: path,
                      onRemove: () {
                        setState(() => _photos.remove(path));
                      },
                    ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take photo'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose'),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          Text(
            'Reports are stored on this device and reviewed before anything is '
            'shared. The community database is open and editable.',
            style: text.labelMedium?.copyWith(color: c.muted, height: 1.45),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: canSubmit ? _submit : null,
            child: const Text('Send report'),
          ),
          if (!canSubmit) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Add a note or a photo before sending.',
              style: text.labelSmall?.copyWith(color: c.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoChip extends StatelessWidget {
  const _PhotoChip({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.file(
            File(path),
            width: 72,
            height: 72,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
                border: Border.all(color: c.border),
              ),
              child: Icon(Icons.close, size: 16, color: c.ink),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfirmationView extends StatelessWidget {
  const _ConfirmationView({required this.report, required this.onDone});

  final ReportSubmission report;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report sent'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: c.softAction,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(Icons.check_rounded, size: 32, color: c.action),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Thanks for helping', style: text.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your correction for ${report.productName} has been queued with a '
            'review timeline below.',
            style: text.bodyMedium?.copyWith(color: c.muted, height: 1.45),
          ),
          const SizedBox(height: AppSpacing.xl),
          SectionHeading(title: 'Review timeline'),
          SectionCard(
            child: Column(
              children: [
                _TimelineRow(
                  title: 'Report received',
                  detail: 'Saved on this device',
                  done: true,
                  timestamp: report.submittedAt,
                ),
                _TimelineRow(
                  title: 'Manual review',
                  detail: 'A reviewer checks the packaging and photo',
                  done: false,
                ),
                _TimelineRow(
                  title: 'Shared with the database',
                  detail: 'Merged into Halal Open Food Facts',
                  done: false,
                  last: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SectionHeading(title: 'Summary'),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DetailRow(label: 'Product', value: report.productName),
                DetailRow(label: 'Barcode', value: report.barcode),
                DetailRow(label: 'Issue', value: report.issue.label),
                DetailRow(
                  label: 'Photos',
                  value: report.imagePaths.isEmpty
                      ? 'None'
                      : '${report.imagePaths.length} attached',
                ),
                DetailRow(label: 'Status', value: report.status.label),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(onPressed: onDone, child: const Text('Done')),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.detail,
    required this.done,
    this.timestamp,
    this.last = false,
  });

  final String title;
  final String detail;
  final bool done;
  final DateTime? timestamp;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: done ? c.action : c.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: done ? c.action : c.border,
                    width: 2,
                  ),
                ),
                child: done
                    ? Icon(Icons.check, size: 12, color: c.onAction)
                    : null,
              ),
              if (!last) Expanded(child: Container(width: 2, color: c.border)),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.bodyLarge?.copyWith(
                      color: done ? c.ink : c.muted,
                      fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: text.labelMedium?.copyWith(color: c.muted),
                  ),
                  if (timestamp != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      _formatTimestamp(timestamp!),
                      style: text.labelSmall?.copyWith(color: c.muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTimestamp(DateTime value) {
    final local = value.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} $hh:$mm';
  }
}
