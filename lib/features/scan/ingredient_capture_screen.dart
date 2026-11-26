import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../data/analysis/ingredient_analyzer.dart';
import '../../shared/widgets/surface_widgets.dart';

/// S03 - Ingredient capture.
///
/// The recovery path when a barcode has no match. One to three label photos are
/// read on-device, then the shopper confirms or corrects the text before it is
/// analysed - the recognition is never presented as infallible.
class IngredientCaptureScreen extends StatefulWidget {
  const IngredientCaptureScreen({super.key});

  @override
  State<IngredientCaptureScreen> createState() =>
      _IngredientCaptureScreenState();
}

enum _Phase { capture, review, working }

class _IngredientCaptureScreenState extends State<IngredientCaptureScreen> {
  final List<String> _photos = [];
  final TextEditingController _textController = TextEditingController();
  _Phase _phase = _Phase.capture;
  String? _message;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _addPhoto(ImageSource source) async {
    if (_photos.length >= 3) return;
    final file = await ImagePicker().pickImage(source: source);
    if (file == null) return;
    setState(() {
      _photos.add(file.path);
      _message = null;
    });
  }

  Future<void> _readLabels() async {
    if (_photos.isEmpty) return;
    setState(() {
      _phase = _Phase.working;
      _message = null;
    });

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final buffer = StringBuffer();
    try {
      for (final path in _photos) {
        final result = await recognizer.processImage(
          InputImage.fromFilePath(path),
        );
        if (result.text.trim().isNotEmpty) {
          buffer.writeln(result.text.trim());
        }
      }
    } finally {
      await recognizer.close();
    }

    if (!mounted) return;
    final text = buffer.toString().trim();

    if (text.length < 4) {
      setState(() {
        _phase = _Phase.capture;
        _message =
            'The label could not be read. It may be too small or reflective - try again with more light.';
      });
      return;
    }

    setState(() {
      _phase = _Phase.review;
      _textController.text = text;
    });
  }

  void _analyze() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    final analysis = IngredientAnalyzer.analyze(text);
    context.pushReplacement(Routes.labelResult, extra: analysis);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredient label'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: switch (_phase) {
        _Phase.working => const _WorkingView(),
        _Phase.review => _ReviewView(
          controller: _textController,
          onBack: () => setState(() => _phase = _Phase.capture),
          onAnalyze: _analyze,
        ),
        _Phase.capture => ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            SectionCard(
              title: 'How to get a clean read',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Tip('Fill the frame with the ingredient panel only.'),
                  _Tip('Keep the label flat and avoid glare or shadows.'),
                  _Tip(
                    'Add a second photo if the panel continues on another side.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_photos.isNotEmpty) ...[
              const SectionHeading(title: 'Photos'),
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photos.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) => _PhotoTile(
                    path: _photos[index],
                    onRemove: () => setState(() => _photos.removeAt(index)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (_message != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: c.softReview,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: c.review.withValues(alpha: 0.4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: c.review, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _message!,
                        style: text.bodyMedium?.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            FilledButton.icon(
              onPressed: _photos.length >= 3
                  ? null
                  : () => _addPhoto(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(
                _photos.isEmpty ? 'Take a photo' : 'Add another photo',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => _addPhoto(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from gallery'),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _photos.isEmpty ? null : _readLabels,
              child: const Text('Read the label'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Photos are processed on this device and are not uploaded.',
              style: text.labelMedium?.copyWith(color: c.muted),
            ),
          ],
        ),
      },
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: c.action,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.path, required this.onRemove});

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
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 96,
              height: 96,
              color: c.background,
              child: Icon(Icons.broken_image_outlined, color: c.muted),
            ),
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: Semantics(
            label: 'Remove photo',
            child: IconButton.filled(
              onPressed: onRemove,
              style: IconButton.styleFrom(
                backgroundColor: c.ink,
                minimumSize: const Size(28, 28),
                padding: EdgeInsets.zero,
              ),
              icon: Icon(Icons.close, size: 15, color: c.background),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewView extends StatelessWidget {
  const _ReviewView({
    required this.controller,
    required this.onBack,
    required this.onAnalyze,
  });

  final TextEditingController controller;
  final VoidCallback onBack;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Text('Check what was read', style: text.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Correct anything the camera misread before it is analysed. '
                'Only the text below is used.',
                style: text.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: controller,
                maxLines: 14,
                minLines: 8,
                textInputAction: TextInputAction.newline,
                style: text.bodyLarge,
                decoration: const InputDecoration(
                  hintText: 'Ingredients: ...',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onBack,
                    child: const Text('Retake'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () {
                      Haptics.selection();
                      onAnalyze();
                    },
                    child: const Text('Analyse'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A single indeterminate line - the app never shows invented progress.
class _WorkingView extends StatelessWidget {
  const _WorkingView();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 180,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: c.border,
                  color: c.action,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Reading the label on this device', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No image leaves your phone.',
              style: text.bodyMedium?.copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    );
  }
}
