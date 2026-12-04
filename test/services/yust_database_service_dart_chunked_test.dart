import 'dart:convert';

import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:yust/src/services/yust_database_service_dart.dart' as dart_db;
import 'package:yust/yust.dart';

/// Covers the chunked list queries of the Dart (googleapis) implementation.
///
/// The service talks to a [MockClient] that answers every `runQuery` request
/// with a fake Firestore REST response, so the real request and parsing code
/// path is exercised without a Firestore connection.
void main() {
  late List<Map<String, dynamic>> requests;
  late List<List<String>> pages;

  dart_db.YustDatabaseService createService() {
    Yust.projectId = 'test-project';
    final yust = Yust.mocked(forUI: false, useSubcollections: true)
      ..authClient = MockClient((request) async {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        final ids = requests.length <= pages.length
            ? pages[requests.length - 1]
            : <String>[];
        return Response(
          jsonEncode([
            for (final id in ids)
              {
                'document': {
                  'name':
                      'projects/test-project/databases/(default)/documents/'
                      'notifications/$id',
                  'fields': {
                    'id': {'stringValue': id},
                  },
                },
              },
          ]),
          200,
        );
      });
    return dart_db.YustDatabaseService(yust: yust);
  }

  final setup = YustDocSetup<YustNotification>(
    collectionName: 'notifications',
    fromJson: YustNotification.fromJson,
    newDoc: YustNotification.new,
  );

  setUp(() {
    requests = [];
    pages = [];
  });

  group('getDocumentIdsChunked', () {
    test('returns the document ids of a single page', () async {
      pages = [
        ['a', 'b'],
      ];
      final service = createService();

      final ids = await service
          .getDocumentIdsChunked(setup, pageSize: 3)
          .toList();

      expect(ids, ['a', 'b']);
      expect(requests, hasLength(1));
    });

    test('paginates over several pages', () async {
      pages = [
        ['a', 'b'],
        ['c', 'd'],
        ['e'],
      ];
      final service = createService();

      final ids = await service
          .getDocumentIdsChunked(setup, pageSize: 2)
          .toList();

      expect(ids, ['a', 'b', 'c', 'd', 'e']);
      expect(requests, hasLength(3));
    });
  });

  group('getListChunked', () {
    test('returns the documents of all pages', () async {
      pages = [
        ['a', 'b'],
        ['c'],
      ];
      final service = createService();

      final docs = await service.getListChunked(setup, pageSize: 2).toList();

      expect(docs.map((doc) => doc.id), ['a', 'b', 'c']);
      expect(requests, hasLength(2));
    });
  });
}
