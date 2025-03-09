import 'package:flutter/material.dart';

class Downloads extends StatelessWidget {
  const Downloads({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Downloads'),
      ),
      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.file_download),
            title: Text('Download ${index + 1}'),
            subtitle: Text('File size: ${(index + 1) * 100} MB'),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add download functionality here
          print('Add Download');
        },
        tooltip: 'Add New Download',
        child: Icon(Icons.add),
      ),
    );
  }
}