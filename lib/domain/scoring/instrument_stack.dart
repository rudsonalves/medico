class InstrumentStack {
  final int type;
  final int count;

  const InstrumentStack({required this.type, required this.count});

  InstrumentStack withCount(int value) =>
      InstrumentStack(type: type, count: value);
}
