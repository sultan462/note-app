import 'package:flutter/material.dart';

class Notetaking extends StatelessWidget {
  Notetaking({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Note Taking')),
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              IconButton(
                icon: Icon(Icons.add),
                onPressed: () {
                  // add note
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
