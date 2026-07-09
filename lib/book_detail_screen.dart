import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

// Model Book & Comment dipindah ke sini
class Book {
  final String title;
  final String author;
  final String image;
  final String description;
  double rating;
  List<Comment> comments;

  Book({
    required this.title,
    required this.author,
    required this.image,
    required this.description,
    this.rating = 0.0,
    List<Comment>? comments,
  }) : comments = comments ?? [];
}

class Comment {
  final String user;
  final String text;
  final bool liked;
  Comment({required this.user, required this.text, this.liked = false});
}

class BookDetailScreen extends StatefulWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  @override
  _BookDetailScreenState createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
        backgroundColor: Colors.orangeAccent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
            ),
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),
                      child: widget.book.image.isNotEmpty
                          ? Image.network(
                              widget.book.image,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 200,
                                color: Colors.orange[100],
                                child: const Icon(Icons.book,
                                    size: 80, color: Colors.orange),
                              ),
                            )
                          : Container(
                              height: 200,
                              color: Colors.orange[100],
                              child: const Icon(Icons.book,
                                  size: 80, color: Colors.orange),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(widget.book.title,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('Penulis: ${widget.book.author}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey)),
                  const SizedBox(height: 20),
                  RatingBar.builder(
                    initialRating: widget.book.rating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemSize: 30.0,
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      setState(() => widget.book.rating = rating);
                    },
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const Text('Deskripsi',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.book.description,
                      style:
                          const TextStyle(fontSize: 16, height: 1.5)),
                  const SizedBox(height: 20),
                  const Divider(),
                  const Text('Komentar',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.book.comments.length,
                    itemBuilder: (context, index) {
                      final comment = widget.book.comments[index];
                      return ListTile(
                        leading: const CircleAvatar(
                            child: Icon(Icons.person)),
                        title: Text(comment.user),
                        subtitle: Text(comment.text),
                        trailing: Icon(
                          comment.liked
                              ? Icons.thumb_up
                              : Icons.thumb_down,
                          color: comment.liked
                              ? Colors.green
                              : Colors.red,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Tambah komentar',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (text) {
                      setState(() {
                        widget.book.comments.add(Comment(
                            user: 'User', text: text, liked: true));
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}