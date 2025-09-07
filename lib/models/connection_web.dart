// ignore: deprecated_member_use
import 'package:drift/web.dart';

// Returns a WebDatabase (IndexedDB) wrapped in Drift’s DatabaseConnection
Future<WebDatabase> constructDb() async {
  return WebDatabase('db.sqlite');
}
