import '../cloud/pack_cloud_source.dart';
import '../local/pack_local_source.dart';
import 'sync_coordinator.dart';

/// Uploads offline changes to shared packs.
SyncTask uploadPacks(PackLocalSource local, PackCloudSource cloud) {
  return (uid) async {
    for (final pending in await local.pendingFor(uid)) {
      await cloud.upload(uid, pending.pack, pending.updatedAt);
      await local.markUploaded(pending.pack.id, pending.updatedAt);
    }
  };
}
