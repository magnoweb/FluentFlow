// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_dao.dart';

// ignore_for_file: type=lint
mixin _$CardDaoMixin on DatabaseAccessor<AppDatabase> {
  $CardTableTable get cardTable => attachedDatabase.cardTable;
  CardDaoManager get managers => CardDaoManager(this);
}

class CardDaoManager {
  final _$CardDaoMixin _db;
  CardDaoManager(this._db);
  $$CardTableTableTableManager get cardTable =>
      $$CardTableTableTableManager(_db.attachedDatabase, _db.cardTable);
}
