import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../models/note.dart';

class SyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collection = "notes"; // simple global notes

  Future<void> sync() async {
    final box = Hive.box<Note>("notes_box");

    // ------------------------------
    // 1️⃣ PUSH UNSYNCED LOCAL NOTES
    // ------------------------------
    for (var note in box.values) {
      if (!note.isSynced || note.deleted) {
        await _uploadToFirebase(note);
        note.isSynced = true;
        note.save();
      }
    }

    // ------------------------------
    // 2️⃣ PULL REMOTE CHANGES
    // ------------------------------
    final remoteNotes = await _firestore.collection(collection).get();

    for (var doc in remoteNotes.docs) {
      final remote = Note.fromFirestore(doc.data());
      final local = box.get(remote.id);

      if (local == null) {
        // Remote exists but not local → download it
        box.put(remote.id, remote);
      } else {
        // If remote syncVersion is newer → overwrite local
        if (remote.syncVersion > local.syncVersion) {
          box.put(remote.id, remote);
        }
      }
    }
  }

  Future<void> _uploadToFirebase(Note note) async {
    await _firestore.collection(collection).doc(note.id).set(
          note.toFirestore(),
        );
  }
}
