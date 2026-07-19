import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'add_document_screen.dart';
import '../../../core/storage/database_provider.dart';
import '../views/document_detail_screen.dart';
import '../views/document_viewer_screen.dart';

// 1. This StateProvider holds the text you type in the search bar.
final searchQueryProvider = StateProvider<String>((ref) => '');

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the database stream to get all saved documents
    final vaultItemsAsync = ref.watch(vaultItemsProvider);

    // Watch the search query text so the UI updates when you type
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Life Vault',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: Column(
        children: [
          // 2. The Search Bar UI added at the top
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) {
                // Update the state provider every time a key is pressed
                ref.read(searchQueryProvider.notifier).state = value;
              },
              decoration: InputDecoration(
                hintText: 'Search Aadhaar, PAN, category...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),

          // 3. The existing list wrapped in an Expanded widget
          Expanded(
            child: vaultItemsAsync.when(
              data: (items) {
                // 4. Filter the items based on the search query
                final filteredItems = items.where((item) {
                  final query = searchQuery.toLowerCase();

                  // Check title and category
                  final titleMatch = item.title.toLowerCase().contains(query);
                  final categoryMatch =
                      item.categoryName.toLowerCase().contains(query);

                  // Check the text scanned by ML Kit (Aadhaar/PAN numbers, etc.)
                  final ocrMatch =
                      (item.ocrText ?? '').toLowerCase().contains(query);

                  // Check your manually added notes
                  final notesMatch =
                      (item.notes ?? '').toLowerCase().contains(query);

                  // Check if any tags match the query
                  final tagsMatch =
                      item.tags.any((tag) => tag.toLowerCase().contains(query));

                  // Return true if ANY of these fields match your search
                  return titleMatch ||
                      categoryMatch ||
                      ocrMatch ||
                      notesMatch ||
                      tagsMatch;
                }).toList();

                // If no items match the search (or the vault is empty)
                if (filteredItems.isEmpty) {
                  return Center(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'Your vault is currently empty.\nTap the + button to add a document.'
                          : 'No documents found matching "$searchQuery".',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                // Render the filtered list
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 12.0),
                      child: ListTile(
                        leading: const Icon(Icons.description,
                            color: Colors.blueAccent),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Category: ${item.categoryName}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DocumentViewerScreen(
                                filePath: item.filePath,
                                title: item.title,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error loading documents: $error'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddDocumentScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Document'),
      ),
    );
  }
}
