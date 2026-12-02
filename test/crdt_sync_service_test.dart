import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quantum_ide/core/services/crdt_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  group('VectorClock', () {
    test('increment and merge preserve causal maximums', () {
      final a = VectorClock()..increment('peerA')..increment('peerA');
      final b = VectorClock()..increment('peerB');

      expect(a.concurrentlyWith(b), isTrue);

      a.merge(b);
      expect(a['peerA'], 2);
      expect(a['peerB'], 1);
      expect(a.concurrentlyWith(b), isFalse);
    });

    test('JSON round-trip preserves clock entries', () {
      final original = VectorClock({'p1': 3, 'p2': 7});
      final restored = VectorClock.fromJson(original.toJson());

      expect(restored['p1'], 3);
      expect(restored['p2'], 7);
    });
  });

  group('CrdtSyncService', () {
    test('applies insert, delete, and remote operations to document state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(crdtSyncServiceProvider);
      service.setLocalPeerId('p1');
      service.initializeDocument('main.dart', initialContent: 'hello');

      service.insert('main.dart', 5, ' world');
      expect(service.getDocumentContent('main.dart'), 'hello world');

      service.delete('main.dart', 5, 6);
      expect(service.getDocumentContent('main.dart'), 'hello');

      service.handleRemoteOperation(
        'main.dart',
        CrdtOperation(
          id: 'remote-1',
          peerId: 'p2',
          type: 'insert',
          position: 5,
          content: '!',
          clock: VectorClock({'p2': 1}),
        ),
      );
      expect(service.getDocumentContent('main.dart'), 'hello!');
    });
  });
}
