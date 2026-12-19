import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 拍照单词本地照片存储管理：
/// 照片文件统一保存在应用私有目录 `<ApplicationSupport>/az_photos/`，
/// 绝不进入 .azbackup.json 备份文件；删除记录时同步清理本地照片。
class PhotoWordStorage {
  const PhotoWordStorage({this.overrideRootDir});

  final Directory? overrideRootDir;

  Future<Directory> _resolveDir() async {
    final root = overrideRootDir ?? await getApplicationSupportDirectory();
    final dir = Directory(p.join(root.path, 'az_photos'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// 将选中的照片拷贝到应用本地目录，返回相对文件名（如 `<syncId>.jpg`）
  Future<String> savePhotoFile({
    required String sourcePath,
    required String syncId,
  }) async {
    final src = File(sourcePath);
    if (!src.existsSync()) {
      throw FileSystemException('源图片不存在', sourcePath);
    }
    final dir = await _resolveDir();
    var ext = p.extension(sourcePath).toLowerCase();
    if (ext != '.jpg' && ext != '.jpeg' && ext != '.png' && ext != '.webp') {
      ext = '.jpg';
    }
    final fileName = '$syncId$ext';
    final dest = File(p.join(dir.path, fileName));
    await src.copy(dest.path);
    return fileName;
  }

  /// 解析本地照片 File（若为跨端导入记录或本机文件不存在则返回 null）
  Future<File?> resolvePhotoFile(String? localPhotoFileName) async {
    if (localPhotoFileName == null || localPhotoFileName.trim().isEmpty) {
      return null;
    }
    final dir = await _resolveDir();
    final file = File(p.join(dir.path, localPhotoFileName.trim()));
    if (!file.existsSync()) return null;
    return file;
  }

  Future<void> deletePhotoFile(String? localPhotoFileName) async {
    if (localPhotoFileName == null || localPhotoFileName.trim().isEmpty) {
      return;
    }
    try {
      final dir = await _resolveDir();
      final file = File(p.join(dir.path, localPhotoFileName.trim()));
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {}
  }
}

final photoWordStorageProvider = Provider<PhotoWordStorage>((ref) {
  return const PhotoWordStorage();
});
