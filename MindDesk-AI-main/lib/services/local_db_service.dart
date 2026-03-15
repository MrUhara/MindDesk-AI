/// local_db_service.dart
/// Handles local SQLite storage for PDF chunks to avoid Firestore search costs.

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pdf_chunk_model.dart';
import 'package:flutter/foundation.dart';

class LocalDbService {
  static final LocalDbService instance = LocalDbService._init();
  static Database? _database;

  LocalDbService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('minddesk_knowledge.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pdf_chunks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        docId TEXT NOT NULL,
        userId TEXT NOT NULL,
        text TEXT NOT NULL,
        pageNumber INTEGER NOT NULL
      )
    ''');
    
    // Index for faster searching
    await db.execute('CREATE INDEX idx_user_doc ON pdf_chunks (userId, docId)');
  }

  /// Bulk inserts chunks into the local database
  Future<void> saveChunks(List<PdfChunkModel> chunks) async {
    final db = await instance.database;
    final batch = db.batch();
    
    for (var chunk in chunks) {
      batch.insert('pdf_chunks', {
        'docId': chunk.docId,
        'userId': chunk.userId,
        'text': chunk.text,
        'pageNumber': chunk.pageNumber,
      });
    }
    
    await batch.commit(noResult: true);
    debugPrint('Saved ${chunks.length} chunks to local DB');
  }

  /// Searches for relevant context locally using keyword matching.
  Future<List<PdfChunkModel>> searchContext(String userId, String query) async {
    final db = await instance.database;
    
    // Clean query
    final terms = query.toLowerCase().split(' ').where((t) => t.length > 3).toList();
    if (terms.isEmpty) return [];

    // Simple SQLite keyword search using LIKE
    // For a more advanced version, we could use FTS5 extension if available
    String whereClause = 'userId = ? AND (';
    List<dynamic> whereArgs = [userId];
    
    for (int i = 0; i < terms.length; i++) {
      whereClause += 'text LIKE ?';
      whereArgs.add('%${terms[i]}%');
      if (i < terms.length - 1) whereClause += ' OR ';
    }
    whereClause += ')';

    final result = await db.query(
      'pdf_chunks',
      where: whereClause,
      whereArgs: whereArgs,
      limit: 5, // Top 5 results for context
    );

    return result.map((json) => PdfChunkModel(
      id: json['id'].toString(),
      userId: json['userId'] as String,
      docId: json['docId'] as String,
      text: json['text'] as String,
      pageNumber: json['pageNumber'] as int,
    )).toList();
  }

  /// Deletes chunks associated with a document
  Future<void> deleteChunks(String docId) async {
    final db = await instance.database;
    await db.delete(
      'pdf_chunks',
      where: 'docId = ?',
      whereArgs: [docId],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
