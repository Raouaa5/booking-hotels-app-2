import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';

import '../../controllers/hotel_controller.dart';
import '../../models/hotel.dart';
import '../screens/login_screen.dart';
import '../screens/visitor_detail_page.dart';

class PublicHomeScreen extends StatefulWidget {
  const PublicHomeScreen({super.key});

  @override
  State<PublicHomeScreen> createState() => _PublicHomeScreenState();
}

class _PublicHomeScreenState extends State<PublicHomeScreen> {
  String searchQuery = '';
  String selectedLocation = '';
  DateTime? startDate;
  DateTime? endDate;

  final TextEditingController _searchController = TextEditingController();

  List<Hotel> filteredHotels(List<Hotel> hotels) {
    return hotels.where((hotel) {
      final matchesName =
      hotel.name.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesLocation = selectedLocation.isEmpty
          ? true
          : hotel.location.toLowerCase() == selectedLocation.toLowerCase();
      return matchesName && matchesLocation;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HotelController>(context, listen: false).loadHotels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Explore Hotels",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.login, color: Colors.black87),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Consumer<HotelController>(
        builder: (context, hotelController, _) {
          if (hotelController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final hotels = hotelController.hotels;
          final filtered = filteredHotels(hotels);
          final isSearching =
              searchQuery.isNotEmpty || selectedLocation.isNotEmpty;

          final popularHotels = hotels.take((hotels.length / 3).ceil()).toList();
          final luxuryHotels = hotels
              .skip((hotels.length / 3).ceil())
              .take((hotels.length / 3).ceil())
              .toList();
          final budgetHotels =
          hotels.skip(2 * (hotels.length / 3).ceil()).toList();

          return Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔍 Search input
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search hotels by name...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 🌍 Location + Date Filter
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value:
                          selectedLocation.isEmpty ? null : selectedLocation,
                          hint: const Text("Select location"),
                          items: hotels
                              .map((h) => h.location)
                              .toSet()
                              .map(
                                (loc) => DropdownMenuItem(
                              value: loc,
                              child: Text(loc, overflow: TextOverflow.ellipsis),
                            ),
                          )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedLocation = value ?? '';
                            });
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final start = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (start != null) {
                              final end = await showDatePicker(
                                context: context,
                                initialDate: start.add(const Duration(days: 1)),
                                firstDate: start,
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (end != null) {
                                setState(() {
                                  startDate = start;
                                  endDate = end;
                                });
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyan,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            (startDate == null || endDate == null)
                                ? "Select stay period"
                                : "From ${startDate!.day}/${startDate!.month} to ${endDate!.day}/${endDate!.month}",
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (!isSearching)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHotelSection('Popular Hotels', popularHotels, screenHeight),
                        const SizedBox(height: 16),
                        _buildHotelSection('Luxury Hotels', luxuryHotels, screenHeight),
                        const SizedBox(height: 16),
                        _buildHotelSection('Budget Hotels', budgetHotels, screenHeight),
                      ],
                    )
                  else
                    Column(
                      children: filtered.map((hotel) => SizedBox(
                        height: 280,
                        child: hotelCard(context, hotel),
                      )).toList(),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHotelSection(String title, List<Hotel> hotels, double screenHeight) {
    if (hotels.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        CarouselSlider.builder(
          itemCount: hotels.length,
          itemBuilder: (context, index, _) => SizedBox(
            height: screenHeight * 0.42,
            child: hotelCard(context, hotels[index]),
          ),
          options: CarouselOptions(
            enlargeCenterPage: true,
            viewportFraction: 0.83,
            autoPlay: true,
            enableInfiniteScroll: true,
            height: screenHeight * 0.42,
          ),
        ),
      ],
    );
  }

  Widget hotelCard(BuildContext context, Hotel hotel) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: Image.asset(
                hotel.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hotel Name
                Text(
                  hotel.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Location / Stars / Price
                Text(
                  "${hotel.location} - ${hotel.stars}⭐ - ${hotel.pricePerMonth} DT/night",
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Make Reservation', style: TextStyle(fontSize: 14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VisitorDetailPage(hotelId: hotel.id),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('See More', style: TextStyle(fontSize: 12, color: Colors.black)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
