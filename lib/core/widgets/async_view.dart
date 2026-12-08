import 'package:flutter/material.dart';

/// Loading / error / content wrapper used by the screens that call the API.
class AsyncView<T> extends StatelessWidget {
  final AsyncSnapshot<T> snapshot;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;

  const AsyncView({
    super.key,
    required this.snapshot,
    required this.builder,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final reloading = snapshot.connectionState == ConnectionState.waiting;

    // While retrying after an error, show the spinner instead of the old error.
    if (snapshot.hasError && !reloading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 60,
                color: Color(0xff8B7565),
              ),
              const SizedBox(height: 15),
              Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffBFA58A),
                ),
                onPressed: onRetry,
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!snapshot.hasData || (snapshot.hasError && reloading)) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: CircularProgressIndicator(color: Color(0xffBFA58A)),
        ),
      );
    }

    return builder(snapshot.data as T);
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
