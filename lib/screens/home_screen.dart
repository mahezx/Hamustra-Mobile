import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/screens/create/create_peminjaman_screen.dart';
import 'package:hamustra_mobile/screens/detail/detail_book_screen.dart';
import 'package:hamustra_mobile/screens/detail/detail_peminjaman_screen.dart';
import 'package:hamustra_mobile/screens/profile_screen.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hamustra_mobile/method/api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {


  @override
  Future<List<Peminjaman>> fetchRecentPeminjaman() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final response = await http.get(
      Uri.parse(apiUrl + '/get-peminjaman?limit=10'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      // Check if the response indicates "is_null": "yes"
      if (responseData.containsKey('is_null') &&
          responseData['is_null'] == 'yes') {
        // Return an empty list if "is_null": "yes"
        return [];
      }

      if (responseData.containsKey('data')) {
        final List<dynamic> dataList = responseData['data'];

        final List<Peminjaman> recentPeminjamanList = dataList.map((item) {
          return Peminjaman(
            id: item['id'] ?? 0,
            peminjaman_id: item['peminjaman_id'] ?? 0,
            userId: item['userId'] ?? 0,
            statusPeminjaman: item['status_peminjaman'] ?? '',
            tanggalPeminjaman: item['tanggal_peminjaman'] ?? '',
            tanggalPengembalian: item['tanggal_pengembalian'] ?? '',
            jumlahBuku: item['jumlah_buku'] ?? 0,
            kodePeminjaman: item['kode_peminjaman'] ?? '',
            bukuId: item['buku_id'] ?? 0,
            judul: item['judul'] ?? '',
            cover: item['cover'] ?? '',
            penulis: item['penulis'] ?? '',
            penerbit: item['penerbit'] ?? '',
            tahunTerbit: item['tahun_terbit'] ?? 0,
            jumlahHalaman: item['jumlah_halaman'] ?? 0,
            keteranganLainnya: item['keterangan_lainnya'] ?? '',
            kategoriBuku: List<String>.from(item['kategori_buku'] ?? []),
            isEnableToBorrow: item['is_enable_to_borrow'] ?? false,
            isBorrowedByUser: item['is_borrowed_by_user'] ?? false,
            isBookmarkedByUser: item['is_bookmarked_by_user'] ?? false,
            hasReviewed: item['has_reviewed'] ?? false,
            totalUlasan: item['total_ulasan'] ?? 0,
            createdAt: item['created_at'] ?? '2020-01-01',
          );
        }).toList();

        return recentPeminjamanList;
      } else {
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load recent peminjaman');
    }
  }

  @override
  Future<List<Buku>> fetchBuku() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final response = await http.get(
      Uri.parse(apiUrl + '/get-buku?limit=10'),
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

    late Future<List<Peminjaman>> recentPeminjamanFuture;
  late Future<List<Buku>> bukuFuture;

  
  @override
  void initState() {
    super.initState();
    // Initialize the Future variables when the state is initialized
    recentPeminjamanFuture = fetchRecentPeminjaman();
    bukuFuture = fetchBuku();
  }

  Future<void> onRefresh() async {
    setState(() {
      recentPeminjamanFuture = fetchRecentPeminjaman();
      bukuFuture = fetchBuku();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 10,
            ),
            Container(
              clipBehavior: Clip.antiAliasWithSaveLayer,
              width: MediaQuery.of(context).size.width * 1,
              height: MediaQuery.of(context).size.width * 0.42,
              margin: const EdgeInsets.only(bottom: 10, left: 18, right: 18),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kBiru, kBiru]),
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              child: Stack(
                children: [
                  Positioned(
                    child: Row(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: Container(
                                width: MediaQuery.of(context).size.width * 0.15,
                                height:
                                    MediaQuery.of(context).size.width * 0.007,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20.0)),
                              ),
                            ),
                            const SizedBox(
                              height: 10.0,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hamustra",
                                    style: GoogleFonts.getFont('Poppins',
                                        textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.055,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white)),
                                  ),
                                  const SizedBox(
                                    height: 5.0,
                                  ),
                                  Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.55,
                                    child: Text(
                                      "Membaca buku merupakan",
                                      style: GoogleFonts.getFont('Poppins',
                                          textStyle: TextStyle(
                                              fontSize: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.028,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                    ),
                                  ),
                                  Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.55,
                                    child: Text(
                                      "Jendela menuju dunia",
                                      style: GoogleFonts.getFont('Poppins',
                                          textStyle: TextStyle(
                                              fontSize: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.028,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                  Positioned(
                    right: -70, // Adjust this value as needed
                    bottom: -30, // Adjust this value as needed
                    child: ClipRect(
                      child: SvgPicture.asset(
                        "assets/svg/background.svg",
                        width: MediaQuery.of(context).size.width * 0.40,
                        height: MediaQuery.of(context).size.width * 0.45,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -20, // Adjust this value as needed
                    bottom: 0, // Adjust this value as needed
                    child: ClipRect(
                      child: SvgPicture.asset(
                        "assets/svg/home.svg",
                        width: MediaQuery.of(context).size.width * 0.34,
                        height: MediaQuery.of(context).size.width * 0.34,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(
                  right: 18, left: 18, top: 12, bottom: 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text('Peminjaman Terbaru',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
            ),

            // ini builder untuk peminjaman
            SizedBox(
              height: MediaQuery.of(context).size.width * 0.8,
              child: FutureBuilder<List<Peminjaman>>(
                future: recentPeminjamanFuture,
                builder: (BuildContext context,
                    AsyncSnapshot<List<Peminjaman>> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 8),
                      scrollDirection: Axis.horizontal,
                      itemCount: 10,
                      itemBuilder: (context, index) {
                        return Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10)),
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          width: MediaQuery.of(context).size.width * 0.32,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Shimmer effect for the entire container
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10)),
                                  width:
                                      MediaQuery.of(context).size.width * 0.32,
                                  height:
                                      MediaQuery.of(context).size.width * 0.50 +
                                          35,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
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
                    } else {
                      final recentPeminjamanList = snapshot.data!;
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 8),
                        scrollDirection: Axis.horizontal,
                        itemCount: recentPeminjamanList.length,
                        itemBuilder: (context, index) {
                          final items = recentPeminjamanList[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        DetailPeminjamanScreen(
                                          detail: items,
                                        )),
                              );
                            },
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              width: MediaQuery.of(context).size.width * 0.32,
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
                                      child: items.cover != null
                                          ? Image.network(
                                              storageUrl + items.cover,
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
                                    items.judul,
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
                                    items.penulis,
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
                                  
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  }
                },
              ),
            ),

            Container(
              margin: const EdgeInsets.only(
                  right: 18, left: 18, top: 12, bottom: 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text('Buku Terbaru',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
            ),

// ini builder untuk buku
            SizedBox(
                height: MediaQuery.of(context).size.width * 0.8,
                child: FutureBuilder<List<Buku>>(
                  future: bukuFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 8),
                        scrollDirection: Axis.horizontal,
                        itemCount: 10,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10)),
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            width: MediaQuery.of(context).size.width * 0.32,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Shimmer effect for the entire container
                                Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    width: MediaQuery.of(context).size.width *
                                        0.32,
                                    height: MediaQuery.of(context).size.width *
                                            0.50 +
                                        35,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    } else if (snapshot.hasError) {
                      print('Error: ${snapshot.error}');
                      return Text('Error: ${snapshot.error}');
                    } else if (snapshot.data == null ||
                        snapshot.data!.isEmpty) {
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
                                "Buku Kosong",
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
                    } else {
                      final bukuList = snapshot.data!;
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 8),
                        scrollDirection: Axis.horizontal,
                        itemCount: bukuList.length,
                        itemBuilder: (context, index) {
                          final items = bukuList[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        DetailBookScreen(detail: items)),
                              );
                            },
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              width: MediaQuery.of(context).size.width * 0.32,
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
                                      child: items.cover != null
                                          ? Image.network(
                                              storageUrl + items.cover,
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
                                    items.judul,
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
                                    items.penulis,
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
                                      initialRating:
                                          double.parse(items.rating.toString() ?? '0'),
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
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                )),
          ],
        ),
      ),
    );
  }
}
