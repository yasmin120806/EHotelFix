import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'homepagestaff.dart';
import 'homepagetechs.dart';
import 'homepagemanager.dart';
import 'assetslist.dart';

class AssetTypelist extends StatelessWidget {

  final String currentUserRole;
  final String currentUserId;
  final String assetType;
  final String assetSubType;

  const AssetTypelist({
    super.key,
    required this.currentUserRole,
    required this.assetType,
    required this.assetSubType,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        centerTitle: true,
        title: Text("$assetSubType List",//change it later
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontFamily: 'Roboto',
        ),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.home_filled, color: Colors.white),
            onPressed: () {

              Widget destination;

              switch(currentUserRole) {
                case 'staff':
                  destination = Homepagestaff(currentUserId: currentUserId, currentUserRole: 'staff',);
                  break;
                case 'technician':
                  destination = Homepagetechs(currentUserId: currentUserId, currentUserRole: 'technician',);
                  break;
                  case 'manager':
                  destination = Homepagemanager(currentUserRole: 'manager', currentUserId: currentUserId,);
                  break;
                default:
                  destination = Homepagestaff(currentUserId: '', currentUserRole: '',);
              }

              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => destination),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('assets').where('assetType', isEqualTo: assetType).where('assetSubType', isEqualTo: assetSubType,).where('isDeleted', isEqualTo: false).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(
                    data['assetID'],
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AssetDetails(assetData: data, currentUserRole: ''),
                      ),
                    );
                  }
                )
              );
            },
          );
        }
      ),
    );
  }
}
