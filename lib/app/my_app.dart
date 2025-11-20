
import 'package:flutter/material.dart';

// 1. إضافة استيراد شاشة التغذية
import 'package:day1/screens/feed_screen.dart'; 


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      
        
          // 2. تعيين شاشة التغذية كشاشة رئيسية للاختبار
          home: FeedScreen(), 
        );
      
    
  }
}