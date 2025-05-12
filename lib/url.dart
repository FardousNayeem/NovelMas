import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html;
import 'package:html/dom.dart' as html_dom;

class SearchResultsModal {
  static void show(BuildContext context, List<String> results) {
    if (results.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No links found')),
      );
      return;
    }

    List<bool> selectedItems = List.generate(results.length, (index) => false);
    bool selectAll = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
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

                  // Select All + Download All
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: selectAll,
                            onChanged: (value) {
                              selectAll = value!;
                              for (int i = 0; i < selectedItems.length; i++) {
                                selectedItems[i] = selectAll;
                              }
                              (context as Element).markNeedsBuild();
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
                          List<String> selectedLinks = [];
                          for (int i = 0; i < results.length; i++) {
                            if (selectedItems[i]) selectedLinks.add(results[i]);
                          }
                          if (selectedLinks.isNotEmpty) {
                            print("Downloading: $selectedLinks");
                            // TODO: Call actual download logic here
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: const Text('Download All', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Scrollable List of URLs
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
                                selectedItems[index] = value!;
                                selectAll = selectedItems.every((e) => e);
                                (context as Element).markNeedsBuild();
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
                                // TODO: Call actual individual download logic here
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
  }

  Future<List<String>> fetchAllChapters(String tocUrl) async {
    List<String> chapterLinks = [];

    // Fetch the main ToC page
    var response = await http.get(Uri.parse(tocUrl));
    if (response.statusCode == 200) {
      var document = html.parse(response.body);

      // Extract direct chapter links
      var chapterAnchors = document.querySelectorAll('a.chapter-link-selector'); // Replace with actual selector
      for (var anchor in chapterAnchors) {
        chapterLinks.add(anchor.attributes['href']!);
      }

      // Extract partition links
      var partitionAnchors = document.querySelectorAll('a.partition-link-selector'); // Replace with actual selector
      for (var partition in partitionAnchors) {
        var partitionUrl = partition.attributes['href']!;
        // Fetch partition page
        var partitionResponse = await http.get(Uri.parse(partitionUrl));
        if (partitionResponse.statusCode == 200) {
          var partitionDocument = html.parse(partitionResponse.body);
          var partitionChapters = partitionDocument.querySelectorAll('a.chapter-link-selector'); // Replace with actual selector
          for (var chapter in partitionChapters) {
            chapterLinks.add(chapter.attributes['href']!);
          }
        }
      }
    }

    return chapterLinks;
  }

}
