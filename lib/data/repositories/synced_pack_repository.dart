import 'dart:async';

import '../../models/question_pack.dart';
import '../cloud/pack_cloud_source.dart';
import '../local/pack_local_source.dart';
import 'pack_repository.dart';

/// Packs live in SQLite; sharing goes through Firestore.
class SyncedPackRepository implements PackRepository {
  SyncedPackRepository({
    required this._local,
    required this._cloud,
    required this._afterSave,
  });

  final PackLocalSource _local;
  final PackCloudSource _cloud;
  final Future<void> Function() _afterSave;

  @override
  Future<List<QuestionPack>> myPacks(String playerId) =>
      _local.packsFor(playerId);

  @override
  Future<List<QuestionPack>> community() => _cloud.shared();

  @override
  Future<void> save(QuestionPack pack, {required String playerId}) async {
    await _local.save(pack, ownerId: playerId);
    unawaited(_afterSave());
  }

  @override
  Future<void> download(QuestionPack pack) => _local.save(pack);
}
