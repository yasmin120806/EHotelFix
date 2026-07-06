import 'dart:io';
import 'package:ehotelfix/homepagemanager.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Addassets extends StatefulWidget {

  final String currentUserId;
  final String currentUserRole;

  const Addassets({
    super.key,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  State<Addassets> createState() => _AddassetsState();
}

class _AddassetsState extends State<Addassets> {

  final _formKey = GlobalKey<FormState>();
  final roomnumController = TextEditingController();
  final quantityController = TextEditingController();

  String? selectedAssetType;
  String? selectedAssetSubType;

  DateTime? selectedDate;

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null){
      setState(() {
        selectedDate = picked;
      });
    }
  }

  final List<String> assetTypes = ['Beds', 'Seating', 'Storage', 'Tables', 'Decor', 'Sleep System', 'Bath Linens', 'Entertainment', 'Convenience', 'Garment Care', 'Closet Accessories', 'Food Services', 'Paper Goods', 'Hard Infrastructure', 'Disposables', 'Hardware Accessories', 'Lights', 'Air-Conditioning', 'Water Heater', 'Toilet', 'Workstations', 'Key Access', 'Lobby Furniture', 'Mobile Stations', 'Cleaning Machine', 'Chemicals & Manual Tools', 'Heavy Machinery', 'Transport', 'Climate & Water', 'Electrical & Tools', 'Fire Countermeasures', 'Egress & Security'];

  final Map<String, List<String>> assetSubTypes = {
    'Beds': ['Base Frames', 'Headboard', 'Mattress'],
    'Seating': ['Chairs', 'Sofa'],
    'Storage': ['Wardrobe', 'Drawer', 'Cabinet'],
    'Tables': ['Nightstands', 'Writing Desk', 'Coffee Table'],
    'Decor': ['Wall Mirror', 'Vanity Mirror', 'Wall Art', 'Window Curtains'],
    'Sleep System': ['Fitted Sheet', 'Flat Top Sheet', 'Pillowcase', 'Comforters', 'Blanket', 'Protective Sheet'],
    'Bath Linens': ['Bath Sheet', 'Towel', 'Hand Towel', 'Washclothes', 'Floor Mats', 'Bathrobes'],
    'Entertainment': ['TV', 'Remote Control'],
    'Convenience': ['Safe', 'Minibar Fridge', 'Kettle', 'Bedside Alarm Clock', 'Landline Phone'],
    'Garment Care': ['Iron', 'Iron Board', 'Hair Dryer'],
    'Closet Accessories': ['Hanger', 'Laundry Bag'],
    'Food Services': ['Coffee Mug', 'Teacup', 'Water Glasses'],
    'Paper Goods': ['Desk Notepad', 'Pen', '"Do Not Disturb" hanger', 'Facial Tissue Box', 'Toilet Paper Roll'],
    'Hard Infrastructure': ['Toilet', 'Shower Stall', 'Sink', 'Counter', 'Makeup Mirror'],
    'Disposables': ['Bottled Shampoo', 'Hair Conditioner', 'Shower Gel', 'Body Lotion', 'Face Bar Soap', 'Dental Kit', 'Cotton Pads', 'Shower Cap'],
    'Hardware Accessories': ['Towel Racks', 'Trash Bin'],
    'Workstations': ['Computers', 'Receipt Printers', 'Credit Card EMV Chip Terminal', 'Document Scanner'],
    'Key Access': ['Room Key Encoders', 'Key-drop Boxes'],
    'Lobby Furniture': ['Sofa', 'Heavy Coffee Table', 'Decorative Rugs', 'Check-in Kiosk'],
    'Mobile Stations': ['Wheeled Janitorial Trolleys'],
    'Cleaning Machine': ['Vacuum Cleaner', 'Floor Cleaner', 'Carpet Cleaner'],
    'Chemicals & Manual Tools': ['Microfiber Cloth', 'Glass Spray', 'Disinfectant', 'Toilet Bowl Acid', '"Wet Floor Sign"', 'Mops', 'Buckets'],
    'Heavy Machinery': ['Washing Machine', 'Tumble Dryer', 'Ironer (for sheets)'],
    'Transport': ['Laundry Sorting Bin', 'Clean Linen Rolling Cages', 'Chemical Dispending Pumps'],
    'Climate & Water': ['HVAC Chiller', 'Multi-Zone Air Handling Units', 'Boiler'],
    'Electrical & Tools': ['Electrical Distribution Panels', 'Backup Diesel Generator', 'Multi-Meters', 'Industrial Mechanic Tool Chest', 'Ladder Set', 'Replacement Part Inventory'],
    'Fire Countermeasures': ['Smoke Detector', 'Heat Detector', 'Fire Sprinkler System', 'Fire Extinguisher', 'Emergency Fire Hose'],
    'Egress & Security': ['Lit Emergency Exit Sign', 'Magnetic Door Crash-Bar', 'CCTV Security Camera', 'Defibrillators', 'First-aid Trauma Kit'],
  };
  
  final Map<String,String> subtypeCode = {
    'Base Frames': 'BFR', 
    'Headboard': 'HDB', 
    'Mattress': 'MAT',
    'Chairs': 'CHR',
    'Sofa': 'SFA',
    'Wardrobe': 'WDB',
    'Drawer': 'DRW',
    'Cabinet': 'CAB',
    'Nightstands': 'NST',
    'Writing Desk': 'WDT',
    'Coffee Table': 'CTF',
    'Wall Mirror': 'WML',
    'Vanity Mirror': 'VMT',
    'Wall Art': 'WAL',
    'Window Curtains': 'WCT',
    'Fitted Sheet': 'FSH',
    'Flat Top Sheet': 'FTS',
    'Pillowcase': 'PLO',
    'Comforters': 'COM',
    'Blanket': 'BLK',
    'Protective Sheet': 'PST',
    'Bath Sheet': 'BSH',
    'Towel': 'TWE',
    'Hand Towel': 'HTW',
    'Washclothes': 'WCL',
    'Floor Mats': 'FMS',
    'Bathrobes': 'BBR',
    'TV': 'TVL',
    'Remote Control': 'RMT',
    'Safe': 'SAF',
    'Minibar Fridge': 'MIF',
    'Kettle': 'KTL',
    'Bedside Alarm Clock': 'BCK',
    'Landline Phone': 'LPH',
    'Iron': 'IRN',
    'Iron Board': 'IBD',
    'Hair Dryer': 'HRY',
    'Hanger': 'HNG',
    'Laundry Bag': 'LBA',
    'Coffee Mug': 'CMG',
    'Teacup': 'TCU',
    'Water Glasses': 'WGL',
    'Desk Notepad': 'DNP',
    'Pen': 'PEN',
    '"Do Not Disturb" hanger': 'DNH',
    'Facial Tissue Box': 'FTB',
    'Toilet Paper Roll': 'TPR',
    'Toilet': 'TOL',
    'Shower Stall': 'SSH',
    'Sink': 'SNK',
    'Counter': 'CNT',
    'Makeup Mirror': 'MKM',
    'Bottled Shampoo': 'BSH',
    'Hair Conditioner': 'HCO',
    'Shower Gel': 'SHG',
    'Body Lotion': 'BLN',
    'Face Bar Soap': 'FBA',
    'Dental Kit': 'DNT',
    'Cotton Pads': 'CPT',
    'Shower Cap': 'SCP',
    'Towel Racks': 'TWR',
    'Trash Bin': 'TRB',
    'Computers': 'CMP',
    'Receipt Printers': 'RPR',
    'Credit Card EMV Chip Terminal': 'CCC',
    'Document Scanner': 'DSC',
    'Room Key Encoders': 'RKE',
    'Key-drop Boxes': 'KDB',
    'Heavy Coffee Table': 'HCT',
    'Decorative Rugs': 'DRG',
    'Check-in Kiosk': 'CKI',
    'Wheeled Janitorial Trolleys': 'WJT',
    'Vacuum Cleaner': 'VCL',
    'Floor Cleaner': 'FCL',
    'Carpet Cleaner': 'CCP',
    'Microfiber Cloth': 'MFC',
    'Glass Spray': 'GSP',
    'Disinfectant': 'DIS',
    'Toilet Bowl Acid': 'TBA',
    '"Wet Floor Sign"': 'WFS',
    'Mops': 'MOP',
    'Buckets': 'BCK',
    'Washing Machine': 'WSH',
    'Tumble Dryer': 'TDR',
    'Ironer (for sheets)': 'IRS',
    'Laundry Sorting Bin': 'LSR',
    'Clean Linen Rolling Cages': 'CLR',
    'Chemical Dispending Pumps': 'CDP',
    'HVAC Chiller': 'HVI',
    'Multi-Zone Air Handling Units': 'MZA',
    'Boiler': 'BLR',
    'Electrical Distribution Panels': 'EDP',
    'Backup Diesel Generator': 'BDG',
    'Multi-Meters': 'MMR',
    'Industrial Mechanic Tool Chest': 'IMC',
    'Ladder Set': 'LSA',
    'Replacement Part Inventory': 'RIP',
    'Smoke Detector': 'SMK',
    'Heat Detector': 'HTD',
    'Fire Sprinkler System': 'FSS',
    'Fire Extinguisher': 'FEE',
    'Emergency Fire Hose': 'EFE',
    'Lit Emergency Exit Sign': 'LES',
    'Magnetic Door Crash-Bar': 'MBC',
    'CCTV Security Camera': 'CCS',
    'Defibrillators': 'DEF',
    'First-aid Trauma Kit': 'FAT',
  };

  DateTime calculateReplacementDate(
      String assetType,
      DateTime dateAdded,
      ) {
    //default
    int days = 0;
    int months = 6;
    int years = 3;

    switch (assetType) {

      case 'Beds':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Seating':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Storage':
        days = 0;
        months = 0;
        years = 5;
        break;

        case 'Tables':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Decor':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Sleep System':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Bath Linens':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Entertainment':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Convenience':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Garment Care':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Closet Accessories':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Food Services':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Paper Goods':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Hard Infrastructure':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Disposables':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Hardware Accessories':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Workstations':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Key Access':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Lobby Furniture':
        days = 0;
        months = 0;
        years = 3;
        break;

        case 'Mobile Stations':
          days = 0;
          months = 0;
          years = 3;
          break;

          case 'Cleaning Machine':
          days = 0;
          months = 0;
          years = 3;
          break;

        case 'Chemicals & Manual Tools':
          days = 0;
          months = 1;
          years = 0;
          break;

        case 'Heavy Machinery':
          days = 0;
          months = 1;
          years = 0;
          break;

        case 'Transport':
          days = 0;
          months = 1;
          years = 0;
          break;

        case 'Climate & Water':
          days = 0;
          months = 1;
          years = 0;
          break;

        case 'Electrical & Tools':
          days = 0;
          months = 1;
          years = 0;
          break;

        case 'Fire Countermeasures':
          days = 0;
          months = 1;
          years = 0;
          break;

        case 'Egress & Security':
          days = 0;
          months = 1;
          years = 0;
          break;
    }
    return DateTime(
      dateAdded.year + years,
      dateAdded.month + months,
      dateAdded.day + days,
    );
    }

  Future<void> saveAsset() async {
    int quantity = int.tryParse(quantityController.text) ?? 1;
    DateTime replacementDate = calculateReplacementDate(selectedAssetType!, selectedDate!);
    for (int i = 0; i < quantity; i++) {
      String code = subtypeCode[selectedAssetSubType]!;
      String assetID = "$code-${roomnumController.text}-${(i+1).toString().padLeft(3, '0')}";

      await FirebaseFirestore.instance.collection('assets').doc(assetID).set({
        'assetID': assetID,
        'roomnum': roomnumController.text,
        'assetType': selectedAssetType,
        'assetSubType': selectedAssetSubType,
        'dateAdded': Timestamp.fromDate(selectedDate!),
        'replacementDate': Timestamp.fromDate(replacementDate),
        'status':'Active',
        'replacementNotified': false,
        'isDeleted': false,
        'disposedDate': null,
        'disposalReason':'',
      });
      }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Asset added successfully"),
      ),
    );
    Navigator.pop(context);
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    int maxlines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxlines,
          validator: validator,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFD6EAF8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        centerTitle: true,
        title: const Text("ADD ASSETS",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
          actions: [
            IconButton(
              icon: const Icon(Icons.home_filled, color: Colors.white),
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Homepagemanager(currentUserRole: 'manager', currentUserId: widget.currentUserId,)),
                );
              },
            )
          ]
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
        child: Column(
          children: [
            buildField(
              label: "ROOM NUMBER",
              controller: roomnumController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Room number is required";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            const Text("ASSET TYPE"),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedAssetType,
              items: assetTypes.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedAssetType = value;
                  selectedAssetSubType = null;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Asset Type is required";
                }
                return null;
              },
              ),
            const SizedBox(height: 20),
            const Text("ASSET SUB TYPE"),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedAssetSubType,
              items: (assetSubTypes[selectedAssetType]?? []).map((subType) {
                return DropdownMenuItem<String>(
                  value: subType,
                  child: Text(subType),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedAssetSubType = value;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Asset Sub Type is required";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            buildField(
              label: "QUANTITY",
              controller: quantityController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Asset Quantity is required";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),
            const Text("DATE ADDED"),
            const SizedBox(height: 8),

            ElevatedButton(
                onPressed: pickDate,
                child: Text(
                  selectedDate == null ? "Pick Date" : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    saveAsset();
                  }
                },
                child: const Text("SAVE ASSET",),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

