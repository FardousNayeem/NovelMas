import 'package:flutter/material.dart';

class SearchResultsModal {
  static void show(BuildContext context, List<String> results) {
    List<bool> selectedItems = List.generate(results.length, (index) => false);
    bool selectAll = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85, // Increased height as per sketch
              minChildSize: 0.4,
              maxChildSize: 0.95,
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

                      // Select All Checkbox + Download All Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: selectAll,
                                onChanged: (value) {
                                  setState(() {
                                    selectAll = value!;
                                    for (int i = 0; i < selectedItems.length; i++) {
                                      selectedItems[i] = selectAll;
                                    }
                                  });
                                },
                              ),
                              const Text(
                                'Select All',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () {
                              // Implement bulk download logic
                              List<String> selectedLinks = [];
                              for (int i = 0; i < results.length; i++) {
                                if (selectedItems[i]) selectedLinks.add(results[i]);
                              }
                              if (selectedLinks.isNotEmpty) {
                                print("Downloading: $selectedLinks");
                              }
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            child: const Text('Download All', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Search Results List (Scrollable)
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: Checkbox(
                                  value: selectedItems[index],
                                  onChanged: (value) {
                                    setState(() {
                                      selectedItems[index] = value!;
                                      selectAll = selectedItems.every((element) => element);
                                    });
                                  },
                                ),
                                title: Text(
                                  results[index],
                                  style: const TextStyle(fontSize: 16),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.download, color: Colors.blue),
                                  onPressed: () {
                                    print("Downloading: ${results[index]}");
                                    // Implement individual download logic
                                  },
                                ),
                              ),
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
      },
    );
  }
}
