import 'package:flutter/material.dart';

class Collections extends StatefulWidget {
  const Collections({Key? key}) : super(key: key);

  @override
  _CollectionsState createState() => _CollectionsState();
}

class _CollectionsState extends State<Collections> {
  List<String> _collectionItems = ['Novel 1', 'Novel 2', 'Novel 3'];

  void _addNewCollection() {
    setState(() {
      _collectionItems.add('New Collection');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Collections'),
      ),
      body: ListView.builder(
        itemCount: _collectionItems.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(_collectionItems[index]),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                setState(() {
                  _collectionItems.removeAt(index);
                });
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCollection,
        tooltip: 'Add New Collection',
        child: Icon(Icons.add),
      ),
    );
  }
}