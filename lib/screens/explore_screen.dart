import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:hamustra_mobile/screens/detail/detail_book_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _currentPage = 1;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Future<List<Buku>> fetchBuku() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final response = await http.get(
      Uri.parse(apiUrl + '/get-buku'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData.containsKey('data')) {
        // return [];
        final List<dynamic> dataList = responseData['data'];

        final List<Buku> recentBukuList = dataList.map((item) {
          return Buku(
            id: item['id'] ?? 0,
            buku_id: item['buku_id'] ?? 0,
            judul: item['judul'] ?? '',
            cover: item['cover'] ?? '',
            penulis: item['penulis'] ?? '',
            penerbit: item['penerbit'] ?? '',
            tahunTerbit: item['tahun_terbit'] ?? 0,
            jumlahHalaman: item['jumlah_halaman'] ?? 0,
            deskripsiBuku: item['deskripsi_buku'] ?? '',
            kategoriBuku: List<String>.from(item['kategori_buku'] ?? []),
            isEnableToBorrow: item['is_enable_to_borrow'] ?? false,
            isBorrowedByUser: item['is_borrowed_by_user'] ?? false,
            isBookmarkedByUser: item['is_bookmarked_by_user'] ?? false,
            waitingPeminjaman: item['waiting_peminjaman'] ?? false,
            rating: item['rating'] ?? 0,
            totalUlasan: item['total_ulasan'] ?? 0,
          );
        }).toList();

        return recentBukuList;
      } else {
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load recent buku');
    }
  }

  late Future<List<Buku>> bukuFuture;

  @override
  void initState() {
    super.initState();
    // Initialize the Future variables when the state is initialized
    bukuFuture = fetchBuku();
  }

  Future<void> onRefresh() async {
    setState(() {
      bukuFuture = fetchBuku();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth =
        (screenWidth - 20 * 4) / 3; // Subtracting margins from screen width
    final itemHeight = itemWidth * 1.5;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(
              height: 10,
            ),
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 20.0,
              ),
              child: Container(
                // height: 40.0,
                decoration: BoxDecoration(
                  color: Color(0xffEFEFEF).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 9,
                      child: Container(
                        padding: const EdgeInsets.only(left: 15.0),
                        child: TextFormField(
                          controller: _searchController,
                          style: GoogleFonts.poppins(
                              color: kTextAbu,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.034),
                          onChanged: (text) {
                            _searchQuery = text;
                          },
                          onFieldSubmitted: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: "Cari Buku..",
                            border: InputBorder.none,
                            hintStyle: GoogleFonts.poppins(
                                color: kTextAbu,
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.034),
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      flex: 2,
                      child: Icon(
                        Icons.search,
                        color: kTextAbu,
                        size: 30.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            FutureBuilder<List<Buku>>(
                future: bukuFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      children: List.generate(
                          20,
                          (index) => Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: itemWidth,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: itemWidth,
                                        height: itemHeight,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Container(
                                        width: double.infinity,
                                        height: 10,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(height: 3),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                9,
                                        height: 10,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                5,
                                        height: 10,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                    );
                  } else if (snapshot.hasError) {
                    // If the future throws an error, display the error message
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else {
                    if (snapshot.data == null || snapshot.data!.isEmpty) {
                      return Container(
                          margin: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.055,
                          ),
                          child: Column(
                            children: [
                              SvgPicture.asset(
                                "assets/svg/KOSONG.svg",
                                width: MediaQuery.of(context).size.width * 0.45,
                                height:
                                    MediaQuery.of(context).size.width * 0.45,
                                fit: BoxFit.cover,
                              ),
                              SizedBox(
                                height: 15,
                              ),
                              Text(
                                "Peminjaman Kosong",
                                style: GoogleFonts.getFont('Montserrat',
                                    textStyle: TextStyle(
                                        color: kBiru,
                                        fontWeight: FontWeight.w600,
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.044)),
                              ),
                            ],
                          ));
                    }
                  }
                  final recentBukuList = snapshot.data ?? [];
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      margin: EdgeInsets.only(left: 20),
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: recentBukuList.where((buku) {
                          // Filter the buku list based on the search query
                          return buku.judul
                                  .toLowerCase()
                                  .contains(_searchQuery.toLowerCase()) ||
                              buku.penulis
                                  .toLowerCase()
                                  .contains(_searchQuery.toLowerCase());
                        }).map((buku) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        DetailBookScreen(detail: buku)),
                              );
                            },
                            child: Container(
                              width: itemWidth,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: buku.cover != null
                                          ? Image.network(
                                              storageUrl + buku.cover,
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.32,
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.50,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.asset(
                                              'assets/img/default.png',
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.32,
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.50,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  Text(
                                    buku.judul, // Use the actual book title
                                    maxLines: 3,
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: kText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 3,
                                  ),
                                  Text(
                                    buku.penulis, // Use the actual author name
                                    maxLines: 1,
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.poppins(
                                      fontSize: 8,
                                      color: kText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  IgnorePointer(
                                    ignoring: true,
                                    child: RatingBar.builder(
                                      initialRating: double.parse(buku.rating.toString() ?? '0'),// Use the actual rating
                                      minRating: 1,
                                      direction: Axis.horizontal,
                                      allowHalfRating: true,
                                      itemCount: 5,
                                      itemSize: 15,
                                      itemPadding: const EdgeInsets.symmetric(
                                          horizontal: 1.0),
                                      itemBuilder: (context, _) => Icon(
                                        Icons.star,
                                        color: kBiru,
                                      ),
                                      onRatingUpdate: (rating) {},
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                })
          ],
        ),
      ),
    );
  }
}
