import 'package:flutter/material.dart';
import '../services/rating_service.dart';

class RatingScreen extends StatefulWidget {
  final String raterId;
  final String ratedUserId;

  const RatingScreen({super.key, required this.raterId, required this.ratedUserId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _rating = 0;
  final _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rate User')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Select Rating:', style: TextStyle(fontSize: 18)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    Icons.star,
                    color: _rating > index ? Colors.amber : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                );
              }),
            ),
            TextField(
              controller: _commentController,
              decoration: InputDecoration(labelText: 'Add a comment (optional)'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await submitRating(widget.raterId, widget.ratedUserId, _rating, _commentController.text);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rating submitted')));
                Navigator.pop(context);
              },
              child: Text('Submit Rating'),
            ),
          ],
        ),
      ),
    );
  }
}
