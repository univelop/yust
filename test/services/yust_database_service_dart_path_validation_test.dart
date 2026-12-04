import 'package:test/test.dart';
import 'package:yust/src/services/yust_database_service_dart.dart' as dart_db;
import 'package:yust/yust.dart';

/// Covers the path validation of the Dart (googleapis) implementation.
///
/// The service is created via `YustDatabaseService.mocked`, which has no
/// Firestore connection. Every call below must therefore fail on the path
/// validation before any request would be sent.
void main() {
  late dart_db.YustDatabaseService service;

  setUp(() {
    Yust.projectId = 'test-project';
    service = dart_db.YustDatabaseService.mocked(
      yust: Yust.mocked(forUI: false, useSubcollections: true),
    );
  });

  YustDocSetup<YustNotification> setup({
    String collectionName = 'recordSpecs/spec1/records',
    String? envId = 'env1',
  }) => YustDocSetup<YustNotification>(
    collectionName: collectionName,
    envId: envId,
    fromJson: YustNotification.fromJson,
    forEnvironment: true,
  );

  final invalidSetups = {
    'a traversal in the collection name': () =>
        setup(collectionName: 'recordSpecs/../records'),
    'an empty collection name segment': () =>
        setup(collectionName: 'recordSpecs//records'),
    'a traversal in the environment id': () => setup(envId: '../otherEnv'),
  };

  final throwsInvalidPath = throwsA(isA<YustInvalidPathSegmentException>());

  group('list queries validate the collection path', () {
    test('getListChunked accepts a valid setup', () {
      expect(() => service.getListChunked(setup()), returnsNormally);
    });

    invalidSetups.forEach((name, invalidSetup) {
      test('getListChunked rejects $name', () {
        expect(() => service.getListChunked(invalidSetup()), throwsInvalidPath);
      });

      test('getDocumentIdsChunked rejects $name', () {
        expect(
          () => service.getDocumentIdsChunked(invalidSetup()),
          throwsInvalidPath,
        );
      });
    });
  });

  group('document reads validate the document path', () {
    invalidSetups.forEach((name, invalidSetup) {
      test('getFromDB rejects $name', () {
        expect(service.getFromDB(invalidSetup(), 'doc1'), throwsInvalidPath);
      });
    });

    test('getFromDB rejects a traversal in the document id', () {
      expect(
        service.getFromDB(setup(), '../../otherEnv/recordSpecs/s/records/r'),
        throwsInvalidPath,
      );
    });
  });
}
