import 'dart:io';
import 'dart:ui';
import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../utils/csv_codec.dart';
import '../utils/date_keys.dart';
import 'local_database_repository.dart';

typedef ShareFileCallback = Future<bool> Function({
  required String fileName,
  required String content,
  required String mimeType,
});

typedef PickBackupFileCallback = Future<String?> Function();

class ExportService {
  ExportService({
    required LocalDatabaseRepository repository,
    ShareFileCallback? shareFileCallback,
    PickBackupFileCallback? pickBackupFileCallback,
  })  : _repository = repository,
        _shareFileCallback = shareFileCallback ?? _defaultShareFile,
        _pickBackupFileCallback =
            pickBackupFileCallback ?? _defaultPickBackupFile;

  final LocalDatabaseRepository _repository;
  final ShareFileCallback _shareFileCallback;
  final PickBackupFileCallback _pickBackupFileCallback;

  Future<bool> exportEpisodesCsv() async {
    final episodes = await _repository.listEpisodes();
    final csv = CsvCodec.encodeEpisodes(episodes);
    final dateSlug = DateKeys.toIsoDate(_repository.now);
    return _shareFileCallback(
      fileName: 'anger_click_episodes_$dateSlug.csv',
      content: csv,
      mimeType: 'text/csv',
    );
  }

  Future<bool> exportBackupJson() async {
    final backupJson = await _repository.exportBackupJson();
    final dateSlug = DateKeys.toIsoDate(_repository.now);
    return _shareFileCallback(
      fileName: 'anger_click_backup_$dateSlug.json',
      content: backupJson,
      mimeType: 'application/json',
    );
  }

  Future<String?> pickBackupJsonContent() {
    return _pickBackupFileCallback();
  }

  static Future<bool> _defaultShareFile({
    required String fileName,
    required String content,
    required String mimeType,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(content, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: mimeType)],
      sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100),
    );
    return true;
  }

  static Future<String?> _defaultPickBackupFile() async {
    const typeGroup = XTypeGroup(label: 'JSON', extensions: ['json']);
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) return null;
    return file.readAsString();
  }
}
