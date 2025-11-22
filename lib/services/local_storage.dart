import 'package:hive/hive.dart';
import '../models/note.dart';

class LocalStorageService {
  final Box<Note> box = Hive.box<Note>('notes_box');

  // Only return NON deleted notes
  List<Note> getAllNotes() => box.values.where((n) => !n.deleted).toList();

  Future<void> saveNote(Note note) async {
    note.updatedAt = DateTime.now();
    note.syncVersion++;       // mark as changed
    note.isSynced = false;     // tell sync service to upload this
    await box.put(note.id, note);
  }

  Future<void> deleteNote(String id) async {
    final note = box.get(id);
    if (note != null) {
      note.deleted = true;      // soft delete
      note.updatedAt = DateTime.now();
      note.syncVersion++;       // change version so sync knows to push
      note.isSynced = false;    // must upload delete change
      await note.save();
    }
  }

  Note? getNote(String id) => box.get(id);
}
