import 'package:flutter/material.dart';
import '../services/request_service.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _senderNameController = TextEditingController();
  final _senderIdController = TextEditingController();
  final _receiverNameController = TextEditingController();
  final _receiverIdController = TextEditingController();
  final _parcelDetailsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Delivery Request')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _senderNameController,
              decoration: InputDecoration(labelText: 'Sender Name'),
            ),
            TextField(
              controller: _senderIdController,
              decoration: InputDecoration(labelText: 'Sender ID'),
            ),
            TextField(
              controller: _receiverNameController,
              decoration: InputDecoration(labelText: 'Receiver Name'),
            ),
            TextField(
              controller: _receiverIdController,
              decoration: InputDecoration(labelText: 'Receiver ID'),
            ),
            TextField(
              controller: _parcelDetailsController,
              decoration: InputDecoration(labelText: 'Parcel Details'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final success = await createDeliveryRequest(
                  _senderNameController.text,
                  _senderIdController.text,
                  _receiverNameController.text,
                  _receiverIdController.text,
                  _parcelDetailsController.text,
                );
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Delivery request created')),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to create delivery request'),
                    ),
                  );
                }
              },
              child: Text('Create Request'),
            ),
          ],
        ),
      ),
    );
  }
}
