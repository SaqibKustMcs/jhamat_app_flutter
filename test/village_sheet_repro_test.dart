import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the village picker bottom sheet used on the Complete Profile screen.
///
/// The search controller must be owned by the screen: the sheet route keeps
/// rebuilding while it animates out (the keyboard closing changes viewInsets),
/// so disposing the controller when the route pops throws
/// "A TextEditingController was used after being disposed."
class _VillagePickerHost extends StatefulWidget {
  const _VillagePickerHost({required this.items, required this.onPick});

  final List<String> items;
  final ValueChanged<String> onPick;

  @override
  State<_VillagePickerHost> createState() => _VillagePickerHostState();
}

class _VillagePickerHostState extends State<_VillagePickerHost> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSheet() {
    _searchController.clear();
    List<String> filtered = List<String>.from(widget.items);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.72,
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (q) => setModalState(() {
                        filtered = widget.items
                            .where((v) => v.toLowerCase().contains(q.toLowerCase()))
                            .toList();
                      }),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return InkWell(
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              WidgetsBinding.instance
                                  .addPostFrameCallback((_) => widget.onPick(item));
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Text(item),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: _showSheet, child: const Text('open'));
  }
}

void main() {
  testWidgets('picking a village from the sheet does not throw', (tester) async {
    String? picked;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: _VillagePickerHost(
          items: const ['Alpha', 'Beta'],
          onPick: (v) => picked = v,
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Focus the search field the way a user would before picking.
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();

    expect(picked, 'Alpha');
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('search filter still works and survives reopening the sheet', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: _VillagePickerHost(items: const ['Alpha', 'Beta'], onPick: (_) {}),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bet');
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Beta'), findsOneWidget);

    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();

    // Reopening must not use a disposed controller and must start unfiltered.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
  });
}
