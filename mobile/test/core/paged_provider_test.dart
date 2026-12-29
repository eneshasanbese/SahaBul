import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/paged_provider.dart';
import 'package:sahabul/core/view_state.dart';

import '../support/numbers_provider.dart';

void main() {
  test('FR-64: üst üste iki loadMore tek istek gönderir', () async {
    final list = NumbersProvider(45);
    await list.load();
    list.requested.clear();

    final first = list.loadMore();
    final second = list.loadMore();
    expect(list.data.more, MoreStatus.loading);
    await Future.wait([first, second]);

    expect(list.requested, [1]);
    expect(list.ids, range(0, 40));
    expect(list.data.more, MoreStatus.idle);
    expect(list.data.totalItems, 45);
  });

  test('FR-64: iki sayfada gelen kayıt bir kez görünür', () async {
    final list = NumbersProvider(45);
    await list.load();
    // Başa yeni kayıt eklendi; 19 numaralı kayıt ikinci sayfaya kaydı.
    list.server.insert(0, const NumberItem(100));

    await list.loadMore();

    expect(list.ids, range(0, 39));
  });

  test('FR-64: düşen devam kartları korur, yeniden deneme aynı sayfayı ister', () async {
    final list = NumbersProvider(45);
    await list.load();
    list.offline = true;
    await list.loadMore();
    expect(list.data.more, MoreStatus.failed);
    expect(list.ids, range(0, 20));

    list
      ..offline = false
      ..requested.clear();
    await list.loadMore();
    expect(list.requested, [1]);
    expect(list.ids, range(0, 40));
  });

  test('FR-64: son sayfadan sonra istek gitmez', () async {
    final list = NumbersProvider(45);
    await list.loadAll();
    expect(list.ids, range(0, 45));
    expect(list.data.hasNext, isFalse);

    list.requested.clear();
    await list.loadMore();
    expect(list.requested, isEmpty);
  });

  test('FR-64: yenileme yüklü sayfaların hepsini ister ve birden değiştirir', () async {
    final list = NumbersProvider(65);
    await list.load();
    await list.loadMore();
    list.requested.clear();
    list.server.removeAt(0);
    final seen = <int>[];
    list.addListener(() => seen.add(list.ids.length));

    await list.refresh();

    expect(list.requested, [0, 1]);
    expect(list.ids, range(1, 41));
    expect(seen.toSet(), {40});
  });

  test('FR-64: düşen yenilemede eski liste kalır, dinleyiciye haber verilir', () async {
    final list = NumbersProvider(45);
    await list.load();
    list.offline = true;
    var told = 0;
    list.addListener(() => told++);

    await list.refresh();

    expect(list.ids, range(0, 20));
    expect(told, 1);
    // Yenileme bitti; sıradaki sayfa istenebilir.
    list.offline = false;
    await list.loadMore();
    expect(list.ids, range(0, 40));
  });

  test('FR-64: devam sürerken yenileme, yenileme sürerken devam başlamaz', () async {
    final list = NumbersProvider(45);
    await list.load();
    list.requested.clear();

    final more = list.loadMore();
    await list.refresh();
    await more;
    expect(list.requested, [1]);

    list.requested.clear();
    final refresh = list.refresh();
    await list.loadMore();
    await refresh;
    expect(list.requested, [0, 1]);
    expect(list.data.more, MoreStatus.idle);
  });

  test('FR-64: load sürerken gelen eski devam cevabı yok sayılır', () async {
    final list = NumbersProvider(45);
    await list.load();
    final gate = list.hold();
    final more = list.loadMore();
    list.release();
    list.server = [for (final id in range(500, 503)) NumberItem(id)];
    await list.load();
    gate.complete();
    await more;

    expect(list.ids, range(500, 503));
  });

  group('FR-64: remove', () {
    test('kaydı hemen çıkarır, sonra bir kez yeniler', () async {
      final list = NumbersProvider(45);
      await list.load();
      list.requested.clear();
      list.deleteOnServer({3});

      final removing = list.remove(3);
      expect(list.ids, [...range(0, 3), ...range(4, 20)]);
      expect(list.data.totalItems, 44);
      await removing;

      expect(list.requested, [0]);
      expect(list.ids, [...range(0, 3), ...range(4, 21)]);
    });

    test('yenileme düşerse kalan 44 kaydın hepsi bir kez görünür', () async {
      final list = NumbersProvider(45);
      await list.load();
      list
        ..deleteOnServer({0})
        ..offline = true;
      await list.remove(0);
      list.offline = false;

      await list.scrollToEnd();

      expect(list.ids, range(1, 45));
    });

    test('eski yenilemenin geç cevabı sıradaki sayfayı değiştirmez', () async {
      final list = NumbersProvider(65);
      await list.load();
      await list.loadMore();
      final gate = list.hold();
      list.deleteOnServer({0});
      final first = list.remove(0);
      list.release();
      list
        ..deleteOnServer({1})
        ..offline = true;
      await list.remove(1);
      list.offline = false;
      gate.complete();
      await first;

      await list.scrollToEnd();

      expect(list.ids, range(2, 65));
    });

    test('tek kayıt çıkınca boş durum gelir', () async {
      final list = NumbersProvider(1);
      await list.load();
      list.deleteOnServer({0});

      final removing = list.remove(0);
      expect(list.state, isA<EmptyState<PagedData<NumberItem>>>());
      await removing;
      expect(list.state, isA<EmptyState<PagedData<NumberItem>>>());
    });

    test('yüklü kayıtlar biter ama devamı varsa liste yeniden yüklenir', () async {
      final list = NumbersProvider(45);
      await list.load();
      final ids = range(0, 20).toSet();
      list.deleteOnServer(ids);

      final removing = list.removeAll(ids);
      expect(list.state, isA<LoadingState<PagedData<NumberItem>>>());
      await removing;
      expect(list.ids, range(20, 40));
    });
  });

  test('FR-64: removeAll ile 25 kayıt çıkıp yenileme düşerse kalan 40 kayıt görünür', () async {
    final list = NumbersProvider(65);
    await list.load();
    await list.loadMore();
    list
      ..requested.clear()
      ..deleteOnServer(range(0, 25).toSet())
      ..offline = true;

    await list.removeAll({...range(0, 25), 900});
    expect(list.data.totalItems, 40);
    expect(list.requested, [0]);

    list.offline = false;
    await list.scrollToEnd();
    expect(list.ids, range(25, 65));
  });

  test('FR-64: listede olmayan kimlik istek göndermez', () async {
    final list = NumbersProvider(45);
    await list.load();
    list.requested.clear();

    await list.removeAll({900, 901});

    expect(list.requested, isEmpty);
    expect(list.data.totalItems, 45);
  });

  group('FR-64: replace', () {
    test('kaydı yerinde değiştirir, istek göndermez', () async {
      final list = NumbersProvider(45);
      await list.load();
      list.requested.clear();

      list.replace(const NumberItem(3, 'yeni'));

      expect(list.data.items[3].text, 'yeni');
      expect(list.ids, range(0, 20));
      expect(list.data.totalItems, 45);
      expect(list.requested, isEmpty);
    });

    test('süren devamın geç cevabı yeni kaydı ezmez, aynı sayfa yeniden istenir', () async {
      final list = NumbersProvider(45);
      await list.load();
      final gate = list.hold();
      final more = list.loadMore();
      list.release();

      list.replace(const NumberItem(3, 'yeni'));
      expect(list.data.more, MoreStatus.idle);
      gate.complete();
      await more;
      expect(list.data.items[3].text, 'yeni');
      expect(list.ids, range(0, 20));

      list.requested.clear();
      await list.loadMore();
      expect(list.requested, [1]);
      expect(list.data.items[3].text, 'yeni');
    });

    test('listede olmayan kayıt bir şey değiştirmez', () async {
      final list = NumbersProvider(5);
      await list.load();
      final before = list.data;

      list.replace(const NumberItem(900));

      expect(list.data, same(before));
    });
  });

  test('FR-64: kapandıktan sonra gelen cevap hata vermez', () async {
    final list = NumbersProvider(45);
    await list.load();
    final more = list.loadMore();
    list.dispose();
    await more;

    final other = NumbersProvider(45);
    await other.load();
    other.offline = true;
    final refresh = other.refresh();
    other.dispose();
    await refresh;
  });
}
