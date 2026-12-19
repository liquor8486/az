import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/config/env_config.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';
import '../data/photo_word_storage.dart';

final photoWordsListProvider = StreamProvider<List<PhotoWordRecord>>((ref) {
  return ref.watch(userDbProvider).watchPhotoWords();
});

final photoWordFileProvider = FutureProvider.family<File?, String?>((
  ref,
  fileName,
) {
  return ref.watch(photoWordStorageProvider).resolvePhotoFile(fileName);
});

/// 拍照识词选图能力（Android 支持拍照 + 相册；Windows 无摄像头仅显示本地选图，绝不崩溃）
class PhotoImagePicker {
  static bool get supportsCamera => Platform.isAndroid || Platform.isIOS;

  static Future<String?> pickFromGallery() async {
    if (Platform.isAndroid || Platform.isIOS) {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      return xfile?.path;
    }
    final picked = await FilePicker.pickFile(
      dialogTitle: '选择要识词的图片',
      type: FileType.image,
    );
    return picked?.path;
  }

  static Future<String?> captureFromCamera() async {
    if (!supportsCamera) return null;
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return xfile?.path;
  }
}

/// 统一入口流程：
/// 1) 未配置 AI Key → 弹出清晰提示与「去设置配置」按钮（不做免费额度、不做账号）
/// 2) 已配置 AI Key → 弹出选图方式（Android：拍照/相册；Windows：仅本地选图）→ 跳转识别结果页
Future<void> startPhotoWordFlow(BuildContext context, WidgetRef ref) async {
  final env = await ref.read(envConfigProvider.future);
  if (!context.mounted) return;

  if (!env.hasDeepSeekApiKey) {
    await showMissingAiKeyDialog(context);
    return;
  }

  final hasCamera = PhotoImagePicker.supportsCamera;
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        '拍照识词',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      content: Text(
        hasCamera
            ? '拍摄或选择一张包含清晰主体的照片，自动识别物体的英文单词。'
            : '当前设备为 Windows 桌面端，请选择一张本地图片进行物体识词。',
        style: TextStyle(
          fontSize: 14,
          height: 1.55,
          color: AzTheme.secondaryTextColor(ctx),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('取消'),
        ),
        if (hasCamera)
          OutlinedButton.icon(
            onPressed: () => Navigator.of(ctx).pop('camera'),
            icon: const Icon(Icons.photo_camera_outlined, size: 18),
            label: const Text('拍照'),
          ),
        FilledButton.icon(
          onPressed: () => Navigator.of(ctx).pop('gallery'),
          icon: const Icon(Icons.photo_library_outlined, size: 18),
          label: Text(hasCamera ? '从相册选图' : '从本地选图'),
        ),
      ],
    ),
  );

  if (choice == null || !context.mounted) return;

  String? pickedPath;
  try {
    pickedPath = choice == 'camera'
        ? await PhotoImagePicker.captureFromCamera()
        : await PhotoImagePicker.pickFromGallery();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('选择图片失败：$e')),
      );
    }
    return;
  }

  if (pickedPath == null || pickedPath.trim().isEmpty || !context.mounted) {
    return;
  }
  context.go('/photo-words/result?image=${Uri.encodeQueryComponent(pickedPath)}');
}

/// 未配置 AI Key 提示弹窗（明确引导前往「我的 → 设置」配置）
Future<void> showMissingAiKeyDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        '请先配置 AI Key',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      content: Text(
        '拍照识词需要调用你在本机配置的 AI 视觉接口 Key（无需账号，不提供免费额度，Key 仅保存在你的本机）。\n\n请前往「我的 → 设置 → AI」填入 API Key 后再试。',
        style: TextStyle(
          fontSize: 14,
          height: 1.6,
          color: AzTheme.secondaryTextColor(ctx),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('暂不配置'),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(ctx).pop();
            context.go('/settings?section=ai');
          },
          icon: const Icon(Icons.tune_rounded, size: 18),
          label: const Text('去设置配置'),
        ),
      ],
    ),
  );
}
