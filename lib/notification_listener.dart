import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'localnotificationservice.dart';

class NotificationListener {

  static StreamSubscription? subscription;

  static void startListening(String userId) {

    subscription?.cancel();

    subscription = FirebaseFirestore.instance
        .collection("notifications")
        .where("to", isEqualTo: userId)
        .where("isRead", isEqualTo: false)
        .snapshots()
        .listen((snapshot) {

      for (var doc in snapshot.docChanges) {
        if (doc.type == DocumentChangeType.added) {
          final data = doc.doc.data()!;

          LocalNotificationService.showNotification(
            title: data["title"],
            body: data["message"],
          );

          doc.doc.reference.update({
            "isRead": true,
          });
        }
      }
    });
  }

  static void stopListening() {
    subscription?.cancel();
  }
}