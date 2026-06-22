import '../infrastructure/DBWraper.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/NoteData.dart';

class Core {
  static int _counter = 1;
  final DBWraper _dbWrapper = DBWraper.instance;

  //interface to the core feaures of the app

  Future<String> _copyImageToAppDir(String imagePath) async {
    // 1. مجلد التطبيق الخاص
    final dir = await getApplicationDocumentsDirectory();

    // 2. إنشاء مجلد للصور داخل التطبيق
    final imagesDir = Directory('${dir.path}/images');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    // 3. اسم الملف الأصلي
    final fileName = basename(imagePath);

    // 4. المسار الجديد داخل التطبيق
    final newPath = '${imagesDir.path}/$fileName';

    // 5. نسخ الملف
    final newImage = await File(imagePath).copy(newPath);

    // 6. نرجع المسار الجديد
    return newImage.path;
  }

  Future<void> _addImage(int noteId, String imagePath) async {
    await _dbWrapper.runSQL(
      'INSERT INTO images (note_id, image_path) VALUES (?, ?)',
      [noteId, imagePath],
    );
  }

  //add a note
  Future<void> addNote(
    String title,
    String content,
    List<String> images,
  ) async {
    images.forEach((imagePath) async {
      // 1. نسخ الصورة إلى مجلد التطبيق
      String newImagePath = await _copyImageToAppDir(imagePath);

      // 2. إضافة الصورة إلى قاعدة البيانات
      await _addImage(_counter, newImagePath);
    });
    await _dbWrapper.runSQL(
      'INSERT INTO notes (id , title , content) VALUES (?,?, ?)',
      [_counter, title, content],
    );
    _counter++;
  }

  Future<List<Map<String, dynamic>>> getNotes() async {
    return await _dbWrapper.runSQL('SELECT id , title FROM notes');
  }

  Future<NoteData> getNote(int noteId) async {
    final db = await _dbWrapper.database;

    // جلب المحتوى
    final contentResult = await db.rawQuery(
      'SELECT content FROM notes WHERE id = ?',
      [noteId],
    );

    final String content = contentResult.isNotEmpty
        ? contentResult.first['content'] as String
        : '';

    // جلب الصور
    final imagesResult = await db.rawQuery(
      'SELECT image_path FROM images WHERE note_id = ?',
      [noteId],
    );

    final List<String> images = imagesResult
        .map((row) => row['image_path'] as String)
        .toList();

    // رجوع كـ Object واضح
    return NoteData(content: content, images: images);
  }

  Future<void> deleteNote(int noteId) async {
    // 1. جلب مسارات الصور المرتبطة بالملاحظة
    final imagesResult = await _dbWrapper.runSQL(
      'SELECT image_path FROM images WHERE note_id = ?',
      [noteId],
    );

    // 2. حذف كل صورة من مجلد التطبيق
    for (var row in imagesResult) {
      final imagePath = row['image_path'] as String;
      final imageFile = File(imagePath);
      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    }

    // 3. حذف الملاحظة من قاعدة البيانات (سيتم حذف الصور تلقائيًا بسبب ON DELETE CASCADE)
    await _dbWrapper.runSQL('DELETE FROM notes WHERE id = ?', [noteId]);
  }

  //get all images for all notes
  Future<List<String>> getAllImages() async {
    final imagesResult = await _dbWrapper.runSQL(
      'SELECT image_path FROM images',
    );
    return imagesResult.map((row) => row['image_path'] as String).toList();
  }
}
