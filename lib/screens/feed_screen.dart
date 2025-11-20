// lib/screens/feed_screen.dart

import 'package:day1/screens/post_details_screen.dart';
import 'package:day1/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedScreen extends StatelessWidget {
  // استخدام Service Class لجلب البيانات
  final FirestoreService _service = FirestoreService();

   FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Social Feed"),
        backgroundColor: Colors.blueGrey,
      ),
      
      // 1. استخدام StreamBuilder للقراءة اللحظية
      body: StreamBuilder<QuerySnapshot>(
        // جلب تيار المنشورات من الخدمة
        stream: _service.getPostsStream(),
        
        builder: (context, snapshot) {
          // حالة الانتظار/التحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // حالة الخطأ
          if (snapshot.hasError) {
            return Center(child: Text("حدث خطأ: ${snapshot.error}"));
          }
          
          // حالة عدم وجود بيانات
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("لا توجد منشورات حالياً. أضف بيانات اختبار في Firebase."),
            );
          }

          // حالة عرض البيانات
          final posts = snapshot.data!.docs;
          
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              var post = posts[index];
              String postId = post.id;
              
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                child: ListTile(
                  title: Text(
                    post['title'] ?? 'Untitled Post',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    post['body'] ?? 'No content',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.comment),
                  onTap: () {
                    // الانتقال لشاشة التفاصيل وتمرير البيانات المطلوبة
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PostDetailsScreen(
                          postId: postId,
                          postTitle: post['title'] ?? 'Untitled',
                          postBody: post['body'] ?? 'No content',
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}