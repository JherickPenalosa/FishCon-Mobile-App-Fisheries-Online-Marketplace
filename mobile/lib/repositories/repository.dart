/// Synchronous, session-local storage for immutable marketplace records.
/// Reads preserve insertion order. Replacing an item keeps its position.
abstract interface class Repository<T extends Object> {
  Iterable<T> get values;
  T? find(String id);
  String nextId();
  void add(T item);
  void update(T item);
  T? delete(String id);
}

class MemoryRepository<T extends Object> implements Repository<T> {
  MemoryRepository(this._prefix, this._idOf, [Iterable<T>? initial]) {
    initial?.forEach(add);
  }

  final String _prefix;
  final String Function(T) _idOf;
  final _items = <String, T>{};
  int _sequence = 0;

  @override
  Iterable<T> get values => _items.values;

  @override
  T? find(String id) => _items[id];

  @override
  String nextId() {
    return '$_prefix${++_sequence}';
  }

  @override
  void add(T item) {
    final id = _idOf(item);
    if (id.trim().isEmpty) throw ArgumentError('A record ID is required.');
    if (_items.containsKey(id)) throw StateError('Duplicate record ID: $id');
    // Imported IDs must stay reserved even after the record is deleted.
    if (id.startsWith(_prefix)) {
      final number = int.tryParse(id.substring(_prefix.length));
      if (number != null && number > _sequence) _sequence = number;
    }
    _items[id] = item;
  }

  @override
  void update(T item) {
    final id = _idOf(item);
    if (!_items.containsKey(id)) throw StateError('Unknown record ID: $id');
    _items[id] = item;
  }

  @override
  T? delete(String id) => _items.remove(id);
}
