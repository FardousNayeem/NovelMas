import 'package:flutter/material.dart';

class SearchResultsModal {
  static void show(BuildContext context, List<String> results) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows full-screen height if needed
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false, // Allows dragging behavior
          initialChildSize: 0.85, // Default height (60% of screen)
          minChildSize: 0.4, // Minimum height (40% of screen)
          maxChildSize: 0.9, // Maximum height (90% of screen)
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Close Button (Top Right)
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  // Title
                  const Text(
                    'Search Results',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Search Results List (Scrollable)
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController, // Enables modal scrolling
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.book),
                          title: Text(results[index]),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
