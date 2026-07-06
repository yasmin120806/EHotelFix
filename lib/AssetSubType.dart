
import 'package:ehotelfix/assetTypeList.dart';
import 'package:flutter/material.dart';

class AssetSubType extends StatelessWidget {

  final String assetType;
  final String assetSubType;
  final String currentUserRole;
  final String currentUserId;

  const AssetSubType({
    super.key,
    required this.assetType,
    required this.assetSubType,
    required this.currentUserRole,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {

    List<String> subTypes = [];
    switch (assetType) {

      case 'Beds':
        subTypes = [
          'Base Frames',
          'Headboard',
          'Mattress',
        ];
        break;

      case 'Seating':
        subTypes = [
          'Chairs',
          'Sofa',
        ];
        break;

      case 'Storage':
        subTypes = [
          'Wardrobe',
          'Drawer',
          'Cabinet',
        ];
        break;

      case 'Tables':
        subTypes = [
          'Nightstands',
          'Writing Desk',
          'Coffee Table',
        ];
        break;

      case 'Decor':
        subTypes = [
          'Wall Mirror',
          'Vanity Mirror',
          'Wall Art',
          'Window Curtains',
        ];
        break;

      case 'Sleep System':
        subTypes = [
          'Fitted Sheet',
          'Flat Top Sheet',
          'Pillowcase',
          'Comforters',
          'Blanket',
          'Protective Sheet',
        ];
        break;

      case 'Bath Linens':
        subTypes = [
          'Bath Sheet',
          'Towel',
          'Hand Towel',
          'Washclothes',
          'Floor Mats',
          'Bathrobes',
        ];
        break;

      case 'Entertainment':
        subTypes = [
          'TV',
          'Remote Control',
        ];
        break;

      case 'Convenience':
        subTypes = [
          'Safe',
          'Minibar Fridge',
          'Kettle',
          'Bedside Alarm Clock',
          'Landline Phone',
        ];
        break;

      case 'Garment Care':
        subTypes = [
          'Iron',
          'Iron Board',
          'Hair Dryer',
        ];
        break;

      case 'Closet Accessories':
        subTypes = [
          'Hanger',
          'Laundry Bag',
        ];
        break;

      case 'Food Service':
        subTypes = [
          'Coffee Mug',
          'Teacup',
          'Water Glasses',
        ];
        break;

      case 'Paper Goods':
        subTypes = [
          'Desk Notepad',
          'Pen',
          '"Do Not Disturb" hanger',
          'Facial Tissue Box',
          'Toilet Paper Roll',
        ];
        break;

      case 'Hard Infrastructure':
        subTypes = [
          'Toilet',
          'Shower Stall',
          'Sink',
          'Counter',
          'Makeup Mirror',
        ];
        break;

      case 'Disposables':
        subTypes = [
          'Bottled Shampoo',
          'Hair Conditioner',
          'Shower Gel',
          'Body Lotion',
          'Face Bar Soap',
          'Dental Kit',
          'Cotton Pads',
          'Shower Cap',
        ];
        break;

      case 'Hardware Accessories':
        subTypes = [
          'Towel Racks',
          'Trash Bin',
        ];
        break;

      case 'Workstations':
        subTypes = [
          'Computers',
          'Receipt Printers',
          'Credit Card EMV Chip Terminal',
          'Document Scanner',
        ];
        break;

      case 'Key Access':
        subTypes = [
          'Room Key Encoders',
          'Key-drop Boxes',
        ];
        break;

      case 'Lobby Furniture':
        subTypes = [
          'Sofa',
          'Heavy Coffee Table',
          'Decorative Rugs',
          'Check-in Kiosk',
        ];
        break;

      case 'Mobile Stations':
        subTypes = [
          'Wheeled Janitorial Trolleys',
        ];
        break;

      case 'Cleaning Machinery':
        subTypes = [
          'Vacuum Cleaner',
          'Floor Cleaner',
          'Carpet Cleaner',
        ];
        break;

      case 'Chemicals & Manual Tools':
        subTypes = [
          'Microfiber Cloth',
          'Glass Spray',
          'Disinfectant',
          'Toilet Bowl Acid',
          '"Wet Floor Sign"',
          'Mops',
          'Buckets',
        ];
        break;

      case 'Heavy Machinery':
        subTypes = [
          'Washing Machine',
          'Tumble Dryer',
          'Ironer (for sheets)',
        ];
        break;

      case 'Transports':
        subTypes = [
          'Laundry Sorting Bin',
          'Clean Linen Rolling Cages',
          'Chemical Dispending Pumps',
        ];
        break;

      case 'Climate & Water':
        subTypes = [
          'HVAC Chiller',
          'Multi-Zone Air Handling Units',
          'Boiler',
        ];
        break;

      case 'Electrical & Tools':
        subTypes = [
          'Electrical Distribution Panels',
          'Backup Diesel Generator',
          'Multi-Meters',
          'Industrial Mechanic Tool Chest',
          'Ladder Set',
          'Replacement Part Inventory',
        ];
        break;

      case 'Fire Countermeasures':
        subTypes = [
          'Smoke Detector',
          'Heat Detector',
          'Fire Sprinkler System',
          'Fire Extinguisher',
          'Emergency Fire Hose',
        ];
        break;

      case 'Egress & Security':
        subTypes = [
          'Lit Emergency Exit Sign',
          'Magnetic Door Crash-Bar',
          'CCTV Security Camera',
          'Defibrillators',
          'First-aid Trauma Kit',
        ];
        break;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        centerTitle: true,
        title: Text("$assetType Sub Type",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2,
        children: subTypes.map((subType) {
          return ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF29B6F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AssetTypelist(
                  currentUserRole: currentUserRole,
                  assetType: assetType,
                  assetSubType: subType,
                  currentUserId: currentUserId,
                ),
                ),
              );
            },
            child: Text(
              subType,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
