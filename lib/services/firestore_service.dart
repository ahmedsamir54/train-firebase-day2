// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // 1. تيار المنشورات (Stream of Posts) - للمطلب الأول
  Stream<QuerySnapshot> getPostsStream() {
    return _db
        .collection('posts')
        // الترتيب حسب وقت الإضافة لضمان ظهور الجديد أولاً
        .orderBy('timestamp', descending: true) 
        .snapshots();
  }

  // 2. تيار التعليقات لمنشور محدد (Stream of Comments) - للمطلب الثاني
  Stream<QuerySnapshot> getCommentsStream(String postId) {
    return _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        // الترتيب حسب وقت الإضافة (الأقدم في الأعلى)
        .orderBy('timestamp', descending: false) 
        .snapshots();
  }
  
  // 3. دالة إضافة تعليق (Add Comment Function) - للمطلب الثاني
  Future<void> addComment(String postId, String commentText) async {
    if (commentText.trim().isEmpty) return;

    await _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .add({
          'text': commentText,
          'timestamp': FieldValue.serverTimestamp(),
          // يمكنك إضافة user ID هنا لاحقاً
        });
  }
}