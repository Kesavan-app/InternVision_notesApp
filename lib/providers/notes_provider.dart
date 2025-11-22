import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';
import '../services/local_storage.dart';
import '../services/sync_service.dart';

class NotesProvider extends ChangeNotifier {
  final LocalStorageService _local = LocalStorageService();
  final SyncService _sync = SyncService();

  bool isSyncing = false;
  List<Note> notes = [];

  NotesProvider() {
    loadNotes();
  }

  void loadNotes() {
    notes = _local.getAllNotes();
    notifyListeners();
  }

  Future<void> addNote(String title, String content) async {
    final id = const Uuid().v4();
    final note = Note(id: id, title: title, content: content);
    await _local.saveNote(note);
    loadNotes();
    syncNow();
  }

  Future<void> updateNote(Note note, String title, String content) async {
    note.title = title;
    note.content = content;
    await _local.saveNote(note);
    loadNotes();
    syncNow();
  }

  Future<void> deleteNote(String id) async {
    await _local.deleteNote(id);
    loadNotes();
    syncNow();
  }

  Future<void> syncNow() async {
    if (isSyncing) return; // prevent double-sync
    isSyncing = true;
    notifyListeners();

    try {
      await _sync.sync(); // make sure this matches your SyncService method name
      loadNotes();
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }
}
