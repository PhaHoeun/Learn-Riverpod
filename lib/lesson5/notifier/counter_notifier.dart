import 'package:flutter_riverpod/flutter_riverpod.dart';

class CounterNotifier extends Notifier {
  @override
  build() => 0;

  void increament() {
    state++;
  }

  void decreament() {
    state--;
  }
}

final counterNotifieProvider = NotifierProvider(CounterNotifier.new);
