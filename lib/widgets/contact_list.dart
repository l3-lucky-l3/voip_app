import 'package:flutter/material.dart';
import 'package:voip_app/services/voip_service.dart';

class ContactList extends StatelessWidget {
  final VoIPService voipService;
  final List<Map<String, String>> contacts = [
    {'id': 'user1', 'name': 'John Doe'},
    {'id': 'user2', 'name': 'Jane Smith'},
    {'id': 'user3', 'name': 'Bob Johnson'},
  ];

  ContactList({Key? key, required this.voipService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        final contact = contacts[index];
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: Text(contact['name']!),
          subtitle: Text('ID: ${contact['id']}'),
          trailing: IconButton(
            icon: const Icon(Icons.call, color: Colors.green),
            onPressed: () {
              voipService.startCall(contact['id']!);
            },
          ),
        );
      },
    );
  }
}
