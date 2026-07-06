import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {

  static Future<void> checkReplacementDates() async {

    final now = Timestamp.now();

    final assets = await FirebaseFirestore.instance
        .collection("assets")
        .where("replacementDate", isLessThanOrEqualTo: now)
        .where("replacementNotified", isEqualTo: false)
        .get();

    for (var asset in assets.docs) {

      final data = asset.data();

      await FirebaseFirestore.instance
          .collection("notifications")
          .add({

        "title": "Replacement Due",

        "body":
        "${data["assetType"]} (${data["assetID"]}) needs replacement.",

        "time": Timestamp.now(),
      });

      await asset.reference.update({
        "replacementNotified": true,
      });
    }
  }
}