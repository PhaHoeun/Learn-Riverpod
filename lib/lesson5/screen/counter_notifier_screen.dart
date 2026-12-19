import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/lesson5/notifier/counter_notifier.dart';
import 'package:material_ui/material_ui.dart';

class CounterNotifierScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counter = ref.watch(counterNotifieProvider);
    final provider = ref.read(counterNotifieProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text('Counter Notifier')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$counter',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        provider.decreament();
                      },
                      child: Text(
                        '-',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        provider.increament();
                      },
                      child: Text(
                        '+',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
