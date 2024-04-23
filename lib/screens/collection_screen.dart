import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/screens/detail/detail_book_screen.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hamustra_mobile/method/api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  @override
  Future<List<KoleksiPribadi>> fetchKolesiPribadi() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final response = await http.get(
      Uri.parse(apiUrl + '/get-koleksi_pribadi'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData.containsKey('data')) {
        final List<dynamic> dataList = responseData['data'];

        final List<KoleksiPribadi> koleksiList = dataList.map((item) {
          return KoleksiPribadi(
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

        return koleksiList;
      } else {
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load koleksi pribadi');
    }
  }

    late Future<List<KoleksiPribadi>> koleksiFuture;

  
  @override
  void initState() {
    super.initState();
    // Initialize the Future variables when the state is initialized
    koleksiFuture = fetchKolesiPribadi();
  }


  Future<void> onRefresh() async {
    setState(() {
      koleksiFuture = fetchKolesiPribadi();
    });
  }

  

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(onRefresh: onRefresh, child: SingleChildScrollView(
       physics: AlwaysScrollableScrollPhysics(),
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
                              height: MediaQuery.of(context).size.width * 0.007,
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
                                  "Koleksi",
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
                                  width:
                                      MediaQuery.of(context).size.width * 0.55,
                                  child: Text(
                                    "Kumpulkan dan koleksi",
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
                                  width:
                                      MediaQuery.of(context).size.width * 0.55,
                                  child: Text(
                                    "Buku-buku favoritmu",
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
                  right: -25, // Adjust this value as needed
                  bottom: 0, // Adjust this value as needed
                  child: ClipRect(
                    child: SvgPicture.asset(
                      "assets/svg/koleksi.svg",
                      width: MediaQuery.of(context).size.width * 0.31,
                      height: MediaQuery.of(context).size.width * 0.31,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 7,
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18.0),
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
          // ERRORRRRRRRRRR
          FutureBuilder<List<KoleksiPribadi>>(
            future: koleksiFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Column(
                  children: [
                    ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      scrollDirection: Axis.vertical,
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Shimmer effect for the cover image
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.25,
                                  height: MediaQuery.of(context).size.width *
                                      0.25 *
                                      1.6,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    // Shimmer effect for the title
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        width: double.infinity,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.036,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Shimmer effect for the author
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        width: double.infinity,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.032,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Shimmer effect for the rating
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        width:
                                            100, // Adjust the width as needed
                                        height:
                                            20, // Adjust the height as needed
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Shimmer effect for the description
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        width: double.infinity,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.054 *
                                                2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    // Shimmer effect for the buttons
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              width: double.infinity,
                                              height: 30,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Container(
                                              width: double.infinity,
                                              height: 30,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    )
                  ],
                );
              } else if (snapshot.hasError) {
                print('Error: ${snapshot.error}');
                return Text('Error: ${snapshot.error}');
              } else if (snapshot.data == null || snapshot.data!.isEmpty) {
                return Container(
                  margin: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.055,
                  ),
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        "assets/svg/KOSONG.svg",
                        width: MediaQuery.of(context).size.width * 0.45,
                        height: MediaQuery.of(context).size.width * 0.45,
                        fit: BoxFit.cover,
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        "Koleksi Kosong",
                        style: GoogleFonts.getFont('Montserrat',
                            textStyle: TextStyle(
                                color: kBiru,
                                fontWeight: FontWeight.w600,
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.044)),
                      ),
                    ],
                  ),
                );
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
                          height: MediaQuery.of(context).size.width * 0.45,
                          fit: BoxFit.cover,
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        Text(
                          "Koleksi Kosong",
                          style: GoogleFonts.getFont('Montserrat',
                              textStyle: TextStyle(
                                  color: kBiru,
                                  fontWeight: FontWeight.w600,
                                  fontSize: MediaQuery.of(context).size.width *
                                      0.044)),
                        ),
                      ],
                    ),
                  );
                }
                final koleksi = snapshot.data!;
                return Column(
                  children: [
                    ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      scrollDirection: Axis.vertical,
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: koleksi.length,
                      itemBuilder: (context, index) {
                        final koleksiPribadi = koleksi[index];
                        final buku = Buku(
                          id: koleksiPribadi.id ?? 0,
                          buku_id: koleksiPribadi.buku_id ?? 0,
                          judul: koleksiPribadi.judul ?? '',
                          cover: koleksiPribadi.cover ?? '',
                          penulis: koleksiPribadi.penulis ?? '',
                          penerbit: koleksiPribadi.penerbit ?? '',
                          tahunTerbit: koleksiPribadi.tahunTerbit ?? 0,
                          jumlahHalaman: koleksiPribadi.jumlahHalaman ?? 0,
                          deskripsiBuku: koleksiPribadi.deskripsiBuku ?? '',
                          kategoriBuku: koleksiPribadi.kategoriBuku ?? [],
                          isEnableToBorrow:
                              koleksiPribadi.isEnableToBorrow ?? false,
                          isBorrowedByUser:
                              koleksiPribadi.isBorrowedByUser ?? false,
                          isBookmarkedByUser:
                              koleksiPribadi.isBookmarkedByUser ?? false,
                          waitingPeminjaman:
                              koleksiPribadi.waitingPeminjaman ?? false,
                          rating: koleksiPribadi.rating ?? 0,
                          totalUlasan: koleksiPribadi.totalUlasan ?? 0,
                        );
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: buku.cover.isNotEmpty
                                    ? Image.network(
                                        storageUrl + buku.cover,
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.25,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.25 *
                                                1.6,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        'assets/img/default.png',
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.25,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.25 *
                                                1.6,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    Text(
                                      buku.judul,
                                      maxLines: 1,
                                      textAlign: TextAlign.left,
                                      style: GoogleFonts.poppins(
                                        color: kText,
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.032,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      buku.penulis,
                                      maxLines: 1,
                                      textAlign: TextAlign.left,
                                      style: GoogleFonts.poppins(
                                        color: kText,
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.028,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    IgnorePointer(
                                      ignoring: true,
                                      child: RatingBar.builder(
                                        initialRating: double.parse(buku.rating.toString() ?? '0'),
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
                                    const SizedBox(height: 8),
                                    Text(
                                      buku.deskripsiBuku,
                                      maxLines: 2,
                                      textAlign: TextAlign.left,
                                      style: GoogleFonts.poppins(
                                        color: kText.withOpacity(0.3),
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.026,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              print(buku.buku_id);
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      DetailBookScreen(
                                                          detail: buku),
                                                ),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              shadowColor: Colors.transparent,
                                              minimumSize:
                                                  Size(double.infinity, 30),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                            ),
                                            child: Text(
                                              'Detail',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: kText,
                                              ),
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
                      },
                    )
                  ],
                );
              }
            },
          )
        ],
      ),
    ));
  }
}
