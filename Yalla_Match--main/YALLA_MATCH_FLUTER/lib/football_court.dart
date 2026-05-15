import 'package:flutter/material.dart';
import 'dart:convert';
import 'booking_page.dart';
import 'package:http/http.dart' as http;

class FootballCourtPage extends StatefulWidget {
  final String userId;

  const FootballCourtPage({
    super.key,
    required this.userId,
  });

  @override
  State<FootballCourtPage> createState() =>
      _FootballCourtPageState();
}

class _FootballCourtPageState
    extends State<FootballCourtPage> {

  List allCourts = [];
  List filteredCourts = [];

  TextEditingController searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCourts();
  }

  Future<void> fetchCourts() async {

    final res = await http.get(
      Uri.parse(
        'https://689f5fa73fed484cf879fb8e.mockapi.io/Court',
      ),
    );

    if (res.statusCode == 200) {

      final data = jsonDecode(res.body);

      setState(() {
        allCourts = data;
        filteredCourts = data;
      });

    } else {
      throw Exception('Failed to load courts');
    }
  }

  void searchCourt(String value) {

    setState(() {

      filteredCourts =
          allCourts.where((court) {

        final name = court['Name']
            .toString()
            .toLowerCase();

        return name.contains(
          value.toLowerCase(),
        );

      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Football Courts",
        ),
      ),

      body: allCourts.isEmpty
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : Column(
              children: [

                Padding(
                  padding:
                      const EdgeInsets.all(10),
                  child: TextField(

                    controller:
                        searchController,

                    onChanged: searchCourt,

                    decoration: InputDecoration(

                      hintText:
                          "Search court...",

                      prefixIcon:
                          const Icon(
                        Icons.search,
                      ),

                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          15,
                        ),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child:
                      filteredCourts.isEmpty
                          ? const Center(
                              child: Text(
                                "No Courts Found",
                              ),
                            )
                          : ListView.builder(

                              itemCount:
                                  filteredCourts
                                      .length,

                              itemBuilder:
                                  (context, index) {

                                final court =
                                    filteredCourts[
                                        index];

                                return Card(

                                  margin:
                                      const EdgeInsets
                                          .all(10),

                                  child: Container(

                                    width:
                                        double
                                            .infinity,

                                    padding:
                                        const EdgeInsets
                                            .all(8),

                                    child: Column(

                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [

                                        if (court[
                                                    'ImgUrl'] !=
                                                null &&
                                            court['ImgUrl'] !=
                                                "")

                                          Image.network(

                                            court[
                                                'ImgUrl'],

                                            width:
                                                double
                                                    .infinity,

                                            height:
                                                150,

                                            fit: BoxFit
                                                .cover,
                                          ),

                                        Padding(

                                          padding:
                                              const EdgeInsets
                                                  .symmetric(
                                            vertical:
                                                4,
                                          ),

                                          child: Text(

                                            court[
                                                    'Name'] ??
                                                "No Name",

                                            style:
                                                const TextStyle(

                                              fontSize:
                                                  16,

                                              fontWeight:
                                                  FontWeight
                                                      .bold,
                                            ),
                                          ),
                                        ),

                                        Text(
                                          court[
                                                  'palce'] ??
                                              "No Place",
                                        ),

                                        Text(
                                          "${court['price'] ?? "0"} EGP",
                                        ),

                                        const SizedBox(
                                          height: 8,
                                        ),

                                        SizedBox(

                                          width:
                                              double
                                                  .infinity,

                                          child:
                                              ElevatedButton(

                                            style:
                                                ElevatedButton
                                                    .styleFrom(
                                              backgroundColor:
                                                  Colors
                                                      .green,
                                            ),

                                            onPressed:
                                                () {

                                              Navigator
                                                  .push(

                                                context,

                                                MaterialPageRoute(

                                                  builder:
                                                      (_) =>
                                                          BookingPage(

                                                    court:
                                                        court,

                                                    userId:
                                                        widget
                                                            .userId,
                                                  ),
                                                ),
                                              );
                                            },

                                            child:
                                                const Text(
                                              "Book Now",
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
    );
  }
}