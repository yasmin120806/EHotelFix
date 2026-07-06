import 'package:flutter/material.dart';

import 'homepagestaff.dart';
import 'homepagetechs.dart';
import 'homepagemanager.dart';
import 'AssetSubType.dart';
import 'addassets.dart';

class AssetType extends StatelessWidget {

  final String currentUserRole;
  final String assetType;
  final String currentUserId;


  const AssetType({
    super.key,
    required this.currentUserRole,
    required this.assetType,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF29B6F6),
        centerTitle: true,
        title: const Text("Asset Type",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
        actions: <Widget>[

          if (currentUserRole == 'manager')
            IconButton(
              icon: const Icon(Icons.add, color: Colors.black),
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Addassets(currentUserId: currentUserId, currentUserRole: 'manager',),
                  ),
                );
              },
            ),

          IconButton(
            icon: const Icon(Icons.home_filled, color: Colors.black),
            onPressed: (){
              Widget destination;

              switch(currentUserRole) {
                case 'staff':
                  destination = Homepagestaff(currentUserRole: 'staff',currentUserId: currentUserId,);
                  break;
                case 'technician':
                  destination = Homepagetechs(currentUserRole: 'technician',currentUserId: currentUserId,);
                  break;
                case 'manager':
                  destination = Homepagemanager(currentUserRole: 'manager',currentUserId: currentUserId);
                  break;
                default:
                  destination = Homepagestaff(currentUserRole: currentUserRole,currentUserId: 'staff',);
              }

              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => destination),
              );
            },
          )
        ],
      ),
      body: Expanded(child: _assetype(context)),

    );
  }

  Widget _assetype(BuildContext context) {
    final types = [
      'Beds',
      'Seating',
      'Storage',
      'Tables',
      'Decor',
      'Sleep System',
      'Bath Linens',
      'Entertainment',
      'Convenience',
      'Garment Care',
      'Closet Accessories',
      'Food Services',
      'Paper Goods',
      'Hard Infrastructure',
      'Disposables',
      'Hardware Accessories',
      'Lights',
      'Air-Conditioning',
      'Water Heater',
      'Toilet',
      'Workstations',
      'Key Access',
      'Lobby Furniture',
      'Mobile Stations',
      'Cleaning Machine',
      'Chemicals & Manual Tools',
      'Heavy Machinery',
      'Transport',
      'Climate & Water',
      'Electrical & Tools',
      'Fire Countermeasures',
      'Egress & Security'
    ];

    return GridView.count(
      padding: const EdgeInsets.all(16),
      crossAxisCount: 2,
      childAspectRatio: 2.0,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        ...types.map((type) {
          return ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF29B6F6),
              foregroundColor: Colors.black,
              fixedSize: const Size(280, 135),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AssetSubType(
                  assetType: type,
                  assetSubType: '',
                  currentUserRole: currentUserRole,
                  currentUserId: currentUserId,
                ),
                ),
              );
            },
            child: Text(type, style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold),
            ),
          );
        }).toList(),
      ],
    );
  }
}
