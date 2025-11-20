// lib/screens/post_details_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:day1/services/firestore_service.dart';

class PostDetailsScreen extends StatefulWidget {
	final String postId;
	final String postTitle;
	final String postBody;

	const PostDetailsScreen({
		Key? key,
		required this.postId,
		required this.postTitle,
		required this.postBody,
	}) : super(key: key);

	@override
	State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
	final FirestoreService _service = FirestoreService();
	final TextEditingController _commentController = TextEditingController();

	@override
	void dispose() {
		_commentController.dispose();
		super.dispose();
	}

	Future<void> _addComment() async {
		final text = _commentController.text.trim();
		if (text.isEmpty) return;
		await _service.addComment(widget.postId, text);
		_commentController.clear();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: const Text('Post Details'),
				backgroundColor: Colors.blueGrey,
			),
			body: Column(
				children: [
					Padding(
						padding: const EdgeInsets.all(12.0),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Text(widget.postTitle,
										style: const TextStyle(
												fontSize: 20, fontWeight: FontWeight.bold)),
								const SizedBox(height: 8),
								Text(widget.postBody),
							],
						),
					),
					const Divider(),
					const Padding(
						padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
						child: Align(
							alignment: Alignment.centerLeft,
							child: Text('التعليقات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
						),
					),
					Expanded(
						child: StreamBuilder<QuerySnapshot>(
							stream: _service.getCommentsStream(widget.postId),
							builder: (context, snapshot) {
								if (snapshot.connectionState == ConnectionState.waiting) {
									return const Center(child: CircularProgressIndicator());
								}
								if (snapshot.hasError) {
									return Center(child: Text('حدث خطأ: ${snapshot.error}'));
								}
								final docs = snapshot.data?.docs ?? [];
								if (docs.isEmpty) {
									return const Center(child: Text('لا توجد تعليقات بعد.')); 
								}
								return ListView.builder(
									itemCount: docs.length,
									itemBuilder: (context, index) {
										final doc = docs[index];
										final text = doc['text'] ?? '';
										return ListTile(
											leading: const Icon(Icons.message),
											title: Text(text),
										);
									},
								);
							},
						),
					),
					SafeArea(
						child: Padding(
							padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
							child: Row(
								children: [
									Expanded(
										child: TextField(
											controller: _commentController,
											decoration: const InputDecoration(
												hintText: 'اكتب تعليقاً...'
											),
										),
									),
									IconButton(
										icon: const Icon(Icons.send),
										onPressed: _addComment,
									),
								],
							),
						),
					),
				],
			),
		);
	}
}
