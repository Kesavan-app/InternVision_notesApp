import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  @HiveField(5)
  bool deleted;

  @HiveField(6)
  int syncVersion;

  @HiveField(7)
  bool isSynced;

  Note({
    required this.id,
    required this.title,
    required this.content,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deleted = false,
    this.syncVersion = 0,
    this.isSynced = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // -----------------------------
  // Convert Note → Firestore Map
  // -----------------------------
  Map<String, dynamic> toFirestore() => {
        'id': id,
        'title': title,
        'content': content,
        'createdAt': createdAt.toUtc(),
        'updatedAt': updatedAt.toUtc(),
        'deleted': deleted,
        'syncVersion': syncVersion,
      };

  // -----------------------------
  // Convert Firestore Map → Note
  // (SAFE VERSION — no crashing)
  // -----------------------------
  static Note fromFirestore(Map<String, dynamic> m) {
    final created = m['createdAt'];
    final updated = m['updatedAt'];

    return Note(
      id: m['id'] ?? '',
      title: m['title'] ?? '',
      content: m['content'] ?? '',

      // SAFE TIMESTAMP HANDLING
      createdAt: created is Timestamp
          ? created.toDate()
          : DateTime.now(),

      updatedAt: updated is Timestamp
          ? updated.toDate()
          : DateTime.now(),

      deleted: (m['deleted'] ?? false) as bool,
      syncVersion: (m['syncVersion'] ?? 0) as int,

      // Firebase data is always synced
      isSynced: true,
    );
  }
}
