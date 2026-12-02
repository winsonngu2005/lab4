import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab4/database.dart';
import 'package:lab4/models.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late AppDatabase store;

  setUp(() async {
    store = await AppDatabase.open(inMemoryDatabasePath);
  });

  tearDown(() async {
    await store.close();
  });

  test('registers and logs in, and rejects invalid credentials', () async {
    final user = await store.register('Demo@Test.com', 'secret1');
    expect(user.email, 'demo@test.com');

    final loggedIn = await store.login('demo@test.com', 'secret1');
    expect(loggedIn.id, user.id);

    await expectLater(
      store.login('demo@test.com', 'wrong'),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      store.register('demo@test.com', 'secret1'),
      throwsA(isA<AuthException>()),
    );
  });

  test('returns the saved aesthetic on the next login', () async {
    final user = await store.register('style@test.com', 'secret1');
    expect(user.aesthetic, isNull);

    await store.setAesthetic(user.id, 'rock_punk');

    final loggedIn = await store.login('style@test.com', 'secret1');
    expect(loggedIn.aesthetic, 'rock_punk');
  });

  test('stores outfits by owner and category and restricts deletion', () async {
    final owner = await store.register('owner@test.com', 'secret1');
    final otherUser = await store.register('other@test.com', 'secret1');
    final photo = Uint8List.fromList([255, 216, 255, 224, 1, 2, 3]);

    final outfitId = await store.addOutfit(
      userId: owner.id,
      category: 'y2k',
      title: 'Weekend fit',
      image: photo,
    );
    await store.addOutfit(
      userId: owner.id,
      category: 'grunge',
      title: '',
      image: photo,
    );

    expect(await store.outfits(owner.id), hasLength(2));
    expect(await store.outfits(otherUser.id), isEmpty);

    final y2k = await store.outfits(owner.id, category: 'y2k');
    expect(y2k.single.title, 'Weekend fit');
    expect(y2k.single.image, orderedEquals(photo));

    final grunge = await store.outfits(owner.id, category: 'grunge');
    expect(grunge.single.title, 'Untitled fit');

    await store.deleteOutfit(otherUser.id, outfitId);
    expect(await store.outfits(owner.id), hasLength(2));

    await store.deleteOutfit(owner.id, outfitId);
    expect(await store.outfits(owner.id, category: 'y2k'), isEmpty);
    expect(await store.outfits(owner.id), hasLength(1));
  });
}