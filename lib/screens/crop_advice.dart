// // import 'package:flutter/material.dart';
// // import 'package:smartcrop_care/view/cropadvice.dart';

// // class CropSelectionScreen extends StatefulWidget {
// //   const CropSelectionScreen({super.key});

// //   @override
// //   State<CropSelectionScreen> createState() => _CropSelectionScreenState();
// // }

// // class _CropSelectionScreenState extends State<CropSelectionScreen> {
// //   final List<Map<String, String>> crops = [
// //     {"name": "Wheat", "image": "images/wheat111.png"},
// //     {"name": "Rice", "image": "images/rice11.png"},
// //     {"name": "Maize", "image": "images/mazin11.png"},
// //     {"name": "Cotton", "image": "images/cotton11.png"},
// //     {"name": "Sugarcane", "image": "images/sugar11.png"},
// //     {"name": "Potato", "image": "images/potato11.png"},
// //     {"name": "Tomato", "image": "images/tomato11.png"},
// //     {"name": "Onion", "image": "images/onion11.png"},
// //     {"name": "Chili", "image": "images/chili11.png"},
// //     {"name": "Garlic", "image": "images/garlic11.png"},
// //     {"name": "Mustard", "image": "images/mustard11.png"},
// //     {"name": "Sunflower", "image": "images/sunflower.png"},
// //     {"name": "Mango", "image": "images/mango11.png"},
// //     {"name": "Banana", "image": "images/banana11.png"},
// //     {"name": "Apple", "image": "images/apple11.png"},
// //     {"name": "Orange", "image": "images/orange11.png"},
// //     {"name": "Guava", "image": "images/guava11.png"},
// //     {"name": "Dates", "image": "images/dates11.png"},
// //     {"name": "Barley", "image": "images/barley11.png"},
// //     {"name": "Millet", "image": "images/millet11.png"},
// //     {"name": "Cucumber", "image": "images/cucumber11.png"},
// //     {"name": "Cabbage", "image": "images/cabbage11.png"},
// //     {"name": "Cauliflower", "image": "images/cauliflower11.png"},
// //     {"name": "Adrak", "image": "images/adrak.png"},
// //     {"name": "Bhindi", "image": "images/bandi11.png"},
// //     {"name": "Spinach", "image": "images/spinach11.png"},
// //     {"name": "Pumpkin", "image": "images/pumpkin11.png"},
// //     {"name": "Eggplant", "image": "images/eggplant11.png"},
// //     {"name": "Radish", "image": "images/radish11.png"},
// //     {"name": "Zucchini", "image": "images/zucchinii11.png"},
// //     {"name": "Carrot", "image": "images/carror111.png"},
// //     {"name": "Strawberry", "image": "images/strawberry11.png"},
// //     {"name": "Lemon", "image": "images/lemon11.png"},
// //     {"name": "Peas", "image": "images/peas11.png"},
// //   ];

// //   late List<bool> selected;
// //   List<Map<String, String>> filteredCrops = [];

// //   @override
// //   void initState() {
// //     super.initState();
// //     selected = List.generate(crops.length, (_) => false);
// //     filteredCrops = List.from(crops); // Initially show all crops
// //   }

// //   /// Get selected crops list
// //   List<String> getSelectedCrops() {
// //     List<String> list = [];
// //     for (int i = 0; i < crops.length; i++) {
// //       if (selected[i]) {
// //         list.add(crops[i]["name"]!);
// //       }
// //     }
// //     return list;
// //   }

// //   /// Confirm button
// //   void confirmSelection() {
// //     List<String> selectedCrops = getSelectedCrops();
// //     if (selectedCrops.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Please select at least one crop")),
// //       );
// //       return;
// //     }
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (_) => CropAdviceScreen(selectedCrops: selectedCrops),
// //       ),
// //     );
// //   }

// //   /// Filter crops based on search input
// //   void filterCrops(String query) {
// //     final lowerQuery = query.toLowerCase();
// //     setState(() {
// //       filteredCrops =
// //           crops
// //               .where((crop) => crop["name"]!.toLowerCase().contains(lowerQuery))
// //               .toList();
// //     });
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     List<String> selectedCrops = getSelectedCrops();

// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],
// //       appBar: AppBar(
// //         title: const Text(
// //           "Select Crop",
// //           style: TextStyle(fontWeight: FontWeight.w400, color: Colors.white),
// //         ),
// //         backgroundColor: Colors.green,
// //         centerTitle: true,
// //         automaticallyImplyLeading: false,
// //       ),
// //       body: Column(
// //         children: [
// //           /// Search Bar
// //           Padding(
// //             padding: const EdgeInsets.all(12),
// //             child: TextField(
// //               onChanged: filterCrops,
// //               decoration: InputDecoration(
// //                 hintText: "Search your crop",
// //                 prefixIcon: const Icon(Icons.search, color: Colors.green),
// //                 filled: true,
// //                 fillColor: Colors.white,
// //                 contentPadding: const EdgeInsets.symmetric(
// //                   vertical: 0,
// //                   horizontal: 16,
// //                 ),
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(16),
// //                   borderSide: BorderSide.none, // remove default border
// //                 ),
// //                 enabledBorder: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(16),
// //                   borderSide: BorderSide(
// //                     color: Colors.green.withOpacity(0.4), // subtle green
// //                     width: 1,
// //                   ),
// //                 ),
// //                 focusedBorder: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(16),
// //                   borderSide: const BorderSide(
// //                     color: Colors.green, // bright green on focus
// //                     width: 2,
// //                   ),
// //                 ),
// //                 hintStyle: TextStyle(color: Colors.grey[500]),
// //               ),
// //             ),
// //           ),

// //           /// Selected Crops (scrollable instantly)
// //           if (selectedCrops.isNotEmpty)
// //             SizedBox(
// //               height: 85,
// //               child: ListView.builder(
// //                 scrollDirection: Axis.horizontal,
// //                 itemCount: selectedCrops.length,
// //                 itemBuilder: (context, index) {
// //                   String crop = selectedCrops[index];
// //                   int cropIndex = crops.indexWhere((e) => e["name"] == crop);
// //                   return GestureDetector(
// //                     onTap: () {
// //                       setState(() {
// //                         selected[cropIndex] = false;
// //                       });
// //                     },
// //                     child: Container(
// //                       margin: const EdgeInsets.symmetric(horizontal: 6),
// //                       child: Column(
// //                         children: [
// //                           CircleAvatar(
// //                             radius: 28,
// //                             backgroundColor: Colors.green[100],
// //                             child: Padding(
// //                               padding: const EdgeInsets.all(6),
// //                               child: Image.asset(
// //                                 crops[cropIndex]["image"]!,
// //                                 fit: BoxFit.contain,
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(height: 5),
// //                           Text(crop, style: const TextStyle(fontSize: 12)),
// //                         ],
// //                       ),
// //                     ),
// //                   );
// //                 },
// //               ),
// //             ),

// //           /// Crop Grid
// //           Expanded(
// //             child: GridView.builder(
// //               padding: const EdgeInsets.all(18),
// //               itemCount: filteredCrops.length,
// //               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
// //                 crossAxisCount: 3,
// //                 mainAxisSpacing: 18,
// //                 crossAxisSpacing: 18,
// //                 childAspectRatio: 0.95,
// //               ),
// //               itemBuilder: (context, index) {
// //                 int originalIndex = crops.indexWhere(
// //                   (c) => c["name"] == filteredCrops[index]["name"],
// //                 );
// //                 bool isSelected = selected[originalIndex];

// //                 return GestureDetector(
// //                   onTap: () {
// //                     setState(() {
// //                       selected[originalIndex] = !selected[originalIndex];
// //                     });
// //                   },
// //                   child: Column(
// //                     children: [
// //                       Container(
// //                         width: 90,
// //                         height: 70,
// //                         decoration: BoxDecoration(
// //                           shape: BoxShape.circle,
// //                           color:
// //                               isSelected ? Colors.green[100] : Colors.grey[200],
// //                           border: Border.all(
// //                             color:
// //                                 isSelected ? Colors.green : Colors.transparent,
// //                             width: 2,
// //                           ),
// //                         ),
// //                         child: Padding(
// //                           padding: const EdgeInsets.all(12),
// //                           child: Image.asset(filteredCrops[index]["image"]!),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 8),
// //                       Text(
// //                         filteredCrops[index]["name"]!,
// //                         textAlign: TextAlign.center,
// //                         maxLines: 2,
// //                         overflow: TextOverflow.ellipsis,
// //                         style: const TextStyle(fontSize: 13),
// //                       ),
// //                     ],
// //                   ),
// //                 );
// //               },
// //             ),
// //           ),

// //           /// Confirm Button
// //           Padding(
// //             padding: const EdgeInsets.all(14),
// //             child: InkWell(
// //               onTap: confirmSelection,
// //               borderRadius: BorderRadius.circular(16),
// //               child: Container(
// //                 height: 55,
// //                 decoration: BoxDecoration(
// //                   borderRadius: BorderRadius.circular(16),
// //                   gradient: const LinearGradient(
// //                     colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
// //                     begin: Alignment.topLeft,
// //                     end: Alignment.bottomRight,
// //                   ),
// //                   boxShadow: const [
// //                     BoxShadow(
// //                       color: Colors.black26,
// //                       blurRadius: 10,
// //                       offset: Offset(0, 4),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Row(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     const Icon(Icons.eco, color: Colors.white, size: 22),
// //                     const SizedBox(width: 10),
// //                     Text(
// //                       "Select Crops (${selectedCrops.length})",
// //                       style: const TextStyle(
// //                         fontSize: 16,
// //                         fontWeight: FontWeight.bold,
// //                         color: Colors.white,
// //                         letterSpacing: 0.5,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:smartcrop_care/screens/cropadvice_ai.dart';

// class CropSelectionScreen extends StatefulWidget {
//   const CropSelectionScreen({super.key});

//   @override
//   State<CropSelectionScreen> createState() => _CropSelectionScreenState();
// }

// class _CropSelectionScreenState extends State<CropSelectionScreen> {
//   final List<Map<String, String>> crops = [
//     {"name": "Wheat", "image": "images/wheat111.png"},
//     {"name": "Rice", "image": "images/rice11.png"},
//     {"name": "Maize", "image": "images/mazin11.png"},
//     {"name": "Cotton", "image": "images/cotton11.png"},
//     {"name": "Sugarcane", "image": "images/sugar11.png"},
//     {"name": "Potato", "image": "images/potato11.png"},
//     {"name": "Tomato", "image": "images/tomato11.png"},
//     {"name": "Onion", "image": "images/onion11.png"},
//     {"name": "Chili", "image": "images/chili11.png"},
//     {"name": "Garlic", "image": "images/garlic11.png"},
//     {"name": "Mustard", "image": "images/mustard11.png"},
//     {"name": "Sunflower", "image": "images/sunflower.png"},
//     {"name": "Mango", "image": "images/mango11.png"},
//     {"name": "Banana", "image": "images/banana11.png"},
//     {"name": "Apple", "image": "images/apple11.png"},
//     {"name": "Orange", "image": "images/orange11.png"},
//     {"name": "Guava", "image": "images/guava11.png"},
//     {"name": "Dates", "image": "images/dates11.png"},
//     {"name": "Barley", "image": "images/barley11.png"},
//     {"name": "Millet", "image": "images/millet11.png"},
//     {"name": "Cucumber", "image": "images/cucumber11.png"},
//     {"name": "Cabbage", "image": "images/cabbage11.png"},
//     {"name": "Cauliflower", "image": "images/cauliflower11.png"},
//     {"name": "Adrak", "image": "images/adrak.png"},
//     {"name": "Bhindi", "image": "images/bandi11.png"},
//     {"name": "Spinach", "image": "images/spinach11.png"},
//     {"name": "Pumpkin", "image": "images/pumpkin11.png"},
//     {"name": "Eggplant", "image": "images/eggplant11.png"},
//     {"name": "Radish", "image": "images/radish11.png"},
//     {"name": "Zucchini", "image": "images/zucchinii11.png"},
//     {"name": "Carrot", "image": "images/carror111.png"},
//     {"name": "Strawberry", "image": "images/strawberry11.png"},
//     {"name": "Lemon", "image": "images/lemon11.png"},
//     {"name": "Peas", "image": "images/peas11.png"},
//   ];

//   late List<bool> selected;
//   List<Map<String, String>> filteredCrops = [];

//   @override
//   void initState() {
//     super.initState();
//     selected = List.generate(crops.length, (_) => false);
//     filteredCrops = List.from(crops);
//   }

//   List<String> getSelectedCrops() {
//     List<String> list = [];
//     for (int i = 0; i < crops.length; i++) {
//       if (selected[i]) {
//         list.add(crops[i]["name"]!);
//       }
//     }
//     return list;
//   }

//   void confirmSelection() {
//     List<String> selectedCrops = getSelectedCrops();
//     if (selectedCrops.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select at least one crop")),
//       );
//       return;
//     }
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => CropAdviceScreen(selectedCrops: selectedCrops),
//       ),
//     );
//   }

//   void filterCrops(String query) {
//     final lowerQuery = query.toLowerCase();
//     setState(() {
//       filteredCrops =
//           crops
//               .where((crop) => crop["name"]!.toLowerCase().contains(lowerQuery))
//               .toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     List<String> selectedCrops = getSelectedCrops();

//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text(
//           "Select Crop",
//           style: TextStyle(fontWeight: FontWeight.w400, color: Colors.white),
//         ),
//         backgroundColor: Colors.green,
//         centerTitle: true,
//         automaticallyImplyLeading: false,
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: TextField(
//               onChanged: filterCrops,
//               decoration: InputDecoration(
//                 hintText: "Search your crop",
//                 prefixIcon: const Icon(Icons.search, color: Colors.green),
//                 filled: true,
//                 fillColor: Colors.white,
//                 contentPadding: const EdgeInsets.symmetric(
//                   vertical: 0,
//                   horizontal: 16,
//                 ),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide.none,
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(
//                     color: Colors.green.withOpacity(0.4),
//                     width: 1,
//                   ),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: const BorderSide(color: Colors.green, width: 2),
//                 ),
//                 hintStyle: TextStyle(color: Colors.grey[500]),
//               ),
//             ),
//           ),

//           if (selectedCrops.isNotEmpty)
//             SizedBox(
//               height: 85,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: selectedCrops.length,
//                 itemBuilder: (context, index) {
//                   String crop = selectedCrops[index];
//                   int cropIndex = crops.indexWhere((e) => e["name"] == crop);
//                   return GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         selected[cropIndex] = false;
//                       });
//                     },
//                     child: Container(
//                       margin: const EdgeInsets.symmetric(horizontal: 6),
//                       child: Column(
//                         children: [
//                           CircleAvatar(
//                             radius: 28,
//                             backgroundColor: Colors.green[100],
//                             child: Padding(
//                               padding: const EdgeInsets.all(6),
//                               child: Image.asset(
//                                 crops[cropIndex]["image"]!,
//                                 fit: BoxFit.contain,
//                                 errorBuilder: (context, error, stackTrace) {
//                                   return const Icon(
//                                     Icons.agriculture,
//                                     size: 30,
//                                   );
//                                 },
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 5),
//                           Text(crop, style: const TextStyle(fontSize: 12)),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),

//           Expanded(
//             child: GridView.builder(
//               padding: const EdgeInsets.all(18),
//               itemCount: filteredCrops.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 mainAxisSpacing: 18,
//                 crossAxisSpacing: 18,
//                 childAspectRatio: 0.95,
//               ),
//               itemBuilder: (context, index) {
//                 int originalIndex = crops.indexWhere(
//                   (c) => c["name"] == filteredCrops[index]["name"],
//                 );
//                 bool isSelected = selected[originalIndex];

//                 return GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       selected[originalIndex] = !selected[originalIndex];
//                     });
//                   },
//                   child: Column(
//                     children: [
//                       Container(
//                         width: 90,
//                         height: 70,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color:
//                               isSelected ? Colors.green[100] : Colors.grey[200],
//                           border: Border.all(
//                             color:
//                                 isSelected ? Colors.green : Colors.transparent,
//                             width: 2,
//                           ),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(12),
//                           child: Image.asset(
//                             filteredCrops[index]["image"]!,
//                             fit: BoxFit.contain,
//                             errorBuilder: (context, error, stackTrace) {
//                               return Icon(
//                                 Icons.agriculture,
//                                 size: 40,
//                                 color: isSelected ? Colors.green : Colors.grey,
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         filteredCrops[index]["name"]!,
//                         textAlign: TextAlign.center,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(fontSize: 13),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: InkWell(
//               onTap: confirmSelection,
//               borderRadius: BorderRadius.circular(16),
//               child: Container(
//                 height: 55,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   boxShadow: const [
//                     BoxShadow(
//                       color: Colors.black26,
//                       blurRadius: 10,
//                       offset: Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(Icons.eco, color: Colors.white, size: 22),
//                     const SizedBox(width: 10),
//                     Text(
//                       "Select Crops (${selectedCrops.length})",
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
