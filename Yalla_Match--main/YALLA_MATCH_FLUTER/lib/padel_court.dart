// import 'package:flutter/material.dart';
// import 'booking_page.dart';
// // color_extensions removed; using SDK Color.withValues

// const Color _bgColor = Color(0xFF050505);
// const Color _cardBg = Color(0xFF0F0F0F);
// const Color _accentGreen = Color(0xFF67F9AD);

// class PadelCourtPage extends StatelessWidget {
//   const PadelCourtPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _bgColor,
//       appBar: AppBar(
//         backgroundColor: _bgColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text('PADEL COURTS', 
//           style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           // Search Bar
//           Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: _cardBg,
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: const Color(0xFF1A1A1A)),
//               ),
//               child: const TextField(
//                 style: TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Search for padel court...',
//                   hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
//                   prefixIcon: Icon(Icons.search, color: _accentGreen),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(vertical: 15),
//                 ),
//               ),
//             ),
//           ),

//           // Padel Courts List
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               itemCount: 4, // عدد الملاعب
//               itemBuilder: (context, index) {
//                 return const PadelCard();
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class PadelCard extends StatelessWidget {
//   const PadelCard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       decoration: BoxDecoration(
//         color: _cardBg,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: const Color(0xFF1A1A1A)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Padel Image (صورة لملعب بادل)
//           Container(
//             height: 160,
//             decoration: BoxDecoration(
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//               image: const DecorationImage(
//                 image: NetworkImage('https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?q=80&w=1000&auto=format&fit=crop'), 
//                 fit: BoxFit.cover,
//               ),
//             ),
//             child: Stack(
//               children: [
//                 Positioned(
//                   top: 10,
//                   right: 10,
//                   child: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(color: Color.fromARGB((0.6 * 255).round(), (Colors.black.r * 255.0).round(), (Colors.black.g * 255.0).round(), (Colors.black.b * 255.0).round()), shape: BoxShape.circle),
//                     child: const Icon(Icons.favorite_border, color: _accentGreen, size: 20),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(15.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text('Padel Pro Center', 
//                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: Color.fromARGB((0.1 * 255).round(), (_accentGreen.r * 255.0).round(), (_accentGreen.g * 255.0).round(), (_accentGreen.b * 255.0).round()),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Text('Indoor', style: TextStyle(color: _accentGreen, fontSize: 10, fontWeight: FontWeight.bold)),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     const Icon(Icons.location_on_outlined, color: Colors.grey, size: 14),
//                     const SizedBox(width: 5),
//                     Text('New Cairo, Egypt', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
//                   ],
//                 ),
//                 const SizedBox(height: 15),
//                 const Divider(color: Color(0xFF1A1A1A), height: 1),
//                 const SizedBox(height: 15),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('Price per hour', style: TextStyle(color: Colors.grey.shade700, fontSize: 11)),
//                         const Text('400 EGP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
//                       ],
//                     ),
//                     ElevatedButton(
//                       onPressed: () => Navigator.of(context).push(MaterialPageRoute(
//                         builder: (_) => const BookingPage(title: 'Padel Pro Center'),
//                       )),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _accentGreen,
//                         foregroundColor: Colors.black,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         elevation: 0,
//                         padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
//                       ),
//                       child: const Text('Book Court', style: TextStyle(fontWeight: FontWeight.bold)),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
