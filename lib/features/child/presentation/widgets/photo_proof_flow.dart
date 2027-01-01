import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kiddo_child/core/utils/photo_proof_capture.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// What the child chose on the photo preview sheet.
enum PhotoProofPreviewAction { retake, use }

/// Signature for the function that captures a photo, injectable for tests.
typedef PhotoProofPicker = Future<String?> Function(ImageSource source);

/// Photo-first quest proof flow.
///
/// 1. Ask where the photo comes from (camera or library).
/// 2. Capture / pick the photo with the existing image_picker package.
/// 3. Show a preview so the child can Retake or Use photo.
///
/// Returns the base64 data URL only after the child confirms with "Use photo".
/// Returns `null` whenever the child cancels at any step.
class PhotoProofFlow {
  PhotoProofFlow._();

  static Future<String?> run(
    BuildContext context, {
    bool animationsEnabled = true,
    PhotoProofPicker? picker,
  }) async {
    final pick = picker ?? PhotoProofCapture.pickFromSource;
    String? errorMessage;

    while (true) {
      if (!context.mounted) return null;
      final source = await showPhotoProofSourceSheet(
        context,
        errorMessage: errorMessage,
      );
      if (source == null || !context.mounted) return null;

      String? dataUrl;
      try {
        dataUrl = await pick(source);
      } on PhotoProofException catch (error) {
        errorMessage = error.message;
        continue;
      } catch (_) {
        errorMessage = source == ImageSource.camera
            ? QuestBoardCopy.photoCameraFailed
            : QuestBoardCopy.photoLibraryFailed;
        continue;
      }

      // Child cancelled the camera or library picker.
      if (dataUrl == null || dataUrl.isEmpty) return null;
      if (!context.mounted) return null;

      final action = await showPhotoProofPreviewSheet(context, dataUrl);
      if (action == PhotoProofPreviewAction.use) {
        return dataUrl;
      }
      if (action == PhotoProofPreviewAction.retake) {
        errorMessage = null;
        continue;
      }
      return null;
    }
  }
}

Future<ImageSource?> showPhotoProofSourceSheet(
  BuildContext context, {
  String? errorMessage,
}) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: KidTokens.card,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => PhotoProofSourceSheet(errorMessage: errorMessage),
  );
}

Future<PhotoProofPreviewAction?> showPhotoProofPreviewSheet(
  BuildContext context,
  String dataUrl,
) {
  return showModalBottomSheet<PhotoProofPreviewAction>(
    context: context,
    backgroundColor: KidTokens.card,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => PhotoProofPreviewSheet(dataUrl: dataUrl),
  );
}

/// Step 1 sheet: pick camera or photo library.
class PhotoProofSourceSheet extends StatelessWidget {
  const PhotoProofSourceSheet({super.key, this.errorMessage});

  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KidTokens.space5,
          KidTokens.space3,
          KidTokens.space5,
          KidTokens.space5,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: KidTokens.cloud300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: KidTokens.space4),
            Text(
              QuestBoardCopy.photoSheetTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              QuestBoardCopy.photoSheetSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: KidTokens.inkMuted,
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: KidTokens.space3),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(KidTokens.space3),
                decoration: BoxDecoration(
                  color: KidTokens.surfaceCoral,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Text(
                  errorMessage!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: KidTokens.coral700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            const SizedBox(height: KidTokens.space4),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context, ImageSource.camera),
                style: FilledButton.styleFrom(
                  backgroundColor: KidTokens.midnight,
                  foregroundColor: KidTokens.white,
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                  ),
                  textStyle: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                icon: const Icon(Icons.photo_camera_rounded, size: 20),
                label: const Text(QuestBoardCopy.photoTakePhoto),
              ),
            ),
            const SizedBox(height: KidTokens.space2),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, ImageSource.gallery),
                style: OutlinedButton.styleFrom(
                  foregroundColor: KidTokens.midnight,
                  side: const BorderSide(color: KidTokens.border),
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                  ),
                  textStyle: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                icon: const Icon(Icons.photo_library_rounded, size: 20),
                label: const Text(QuestBoardCopy.photoChooseLibrary),
              ),
            ),
            const SizedBox(height: KidTokens.space1),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(QuestBoardCopy.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 2 sheet: preview the photo before it is submitted.
class PhotoProofPreviewSheet extends StatelessWidget {
  const PhotoProofPreviewSheet({
    super.key,
    required this.dataUrl,
    this.onRetake,
    this.onUsePhoto,
  });

  final String dataUrl;
  final VoidCallback? onRetake;
  final VoidCallback? onUsePhoto;

  Uint8List? _decode() {
    final comma = dataUrl.indexOf(',');
    if (comma <= 0) return null;
    try {
      return base64Decode(dataUrl.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bytes = _decode();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KidTokens.space5,
          KidTokens.space3,
          KidTokens.space5,
          KidTokens.space5,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: KidTokens.cloud300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: KidTokens.space4),
            Text(
              QuestBoardCopy.photoPreviewTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: KidTokens.space3),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 320),
              decoration: BoxDecoration(
                color: KidTokens.background,
                borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                border: Border.all(color: KidTokens.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: bytes == null
                  ? const Padding(
                      padding: EdgeInsets.all(KidTokens.space6),
                      child: Icon(
                        Icons.broken_image_rounded,
                        size: 40,
                        color: KidTokens.inkMuted,
                      ),
                    )
                  : Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Padding(
                            padding: EdgeInsets.all(KidTokens.space6),
                            child: Icon(
                              Icons.broken_image_rounded,
                              size: 40,
                              color: KidTokens.inkMuted,
                            ),
                          ),
                    ),
            ),
            const SizedBox(height: KidTokens.space4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        onRetake ??
                        () => Navigator.pop(
                          context,
                          PhotoProofPreviewAction.retake,
                        ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: KidTokens.midnight,
                      side: const BorderSide(color: KidTokens.border),
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                      ),
                      textStyle: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(QuestBoardCopy.photoRetake),
                  ),
                ),
                const SizedBox(width: KidTokens.space2),
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        onUsePhoto ??
                        () =>
                            Navigator.pop(context, PhotoProofPreviewAction.use),
                    style: FilledButton.styleFrom(
                      backgroundColor: KidTokens.midnight,
                      foregroundColor: KidTokens.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                      ),
                      textStyle: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(QuestBoardCopy.photoUsePhoto),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
