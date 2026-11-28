import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.onSignOut,
    this.onOpenProfile,
    this.onOpenDocuments,
    this.onOpenLoginHistory,
    this.onOpenLoans,
    this.onOpenRepayments,
  });

  final Future<void> Function()? onSignOut;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenDocuments;
  final VoidCallback? onOpenLoginHistory;
  final VoidCallback? onOpenLoans;
  final VoidCallback? onOpenRepayments;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Demo Home Page'),
        actions: [
          if (widget.onOpenProfile != null)
            IconButton(
              tooltip: 'My profile',
              onPressed: widget.onOpenProfile,
              icon: const Icon(Icons.person_outline),
            ),
          if (widget.onOpenDocuments != null)
            IconButton(
              tooltip: 'KYC documents',
              onPressed: widget.onOpenDocuments,
              icon: const Icon(Icons.folder_open_outlined),
            ),
          if (widget.onOpenLoginHistory != null)
            IconButton(
              tooltip: 'Login history',
              onPressed: widget.onOpenLoginHistory,
              icon: const Icon(Icons.history),
            ),
          if (widget.onOpenLoans != null)
            IconButton(
              tooltip: 'Loans',
              onPressed: widget.onOpenLoans,
              icon: const Icon(Icons.account_balance_wallet_outlined),
            ),
          if (widget.onOpenRepayments != null)
            IconButton(
              tooltip: 'Repayments',
              onPressed: widget.onOpenRepayments,
              icon: const Icon(Icons.receipt_long_outlined),
            ),
          if (widget.onSignOut != null)
            IconButton(
              tooltip: 'Sign out',
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _counter++),
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
