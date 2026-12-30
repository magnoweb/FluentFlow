import 'package:drift/native.dart';
import 'package:fluentflow/data/local/database.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

/// Banco em memória, com o mesmo SQLite que vai na app.
AppDatabase openTestDatabase({void Function(Database)? setup}) =>
    AppDatabase.forTesting(NativeDatabase.memory(setup: setup));
