import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/screens/detail/detail_denda_screen.dart';
import 'package:hamustra_mobile/screens/detail/detail_peminjaman_screen.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hamustra_mobile/method/api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';

class PeminjamanScreen extends StatefulWidget {
  const PeminjamanScreen({super.key});

  @override
  State<PeminjamanScreen> createState() => _PeminjamanScreenState();
}

class _PeminjamanScreenState extends State<PeminjamanScreen> {
  List<String> categories = ["Terjadwal", "Riwayat Peminjaman", "Denda"];
  String selectedCategory = "Terjadwal";

  @override
  Future<List<Peminjaman>> fetchPeminjaman(
      {List<String>? statusPeminjaman}) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');

    final queryParams = <String, dynamic>{};
    if (statusPeminjaman != null && statusPeminjaman.isNotEmpty) {
      queryParams['status_peminjaman'] = statusPeminjaman.join(',');
    }

    final response = await http.get(
      Uri.parse(apiUrl + '/get-peminjaman')
          .replace(queryParameters: queryParams),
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
  Future<List<Denda>> fetchDenda() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final response = await http.get(
      Uri.parse(apiUrl + '/get-denda'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData.containsKey('data')) {
        final List<dynamic> dataList = responseData['data'];

        final List<Denda> dendaList = dataList.map((item) {
          return Denda(
            id: item['id'],
            dendaId: item['denda_id'],
            kategoriDenda: item['kategori_denda'],
            totalDenda: item['total_denda'],
            statusDenda: item['status_denda'],
            jumlahDibayar: item['jumlah_dibayar'],
            createdAt: item['created_at'],
            statusPeminjaman: item['status_peminjaman'],
            kodePeminjaman: item['kode_peminjaman'],
            tanggalPeminjaman: item['tanggal_peminjaman'],
            tanggalPengembalian: item['tanggal_pengembalian'],
            judul: item['judul'],
            cover: item['cover'],
            penulis: item['penulis'],
            penerbit: item['penerbit'],
            tahunTerbit: item['tahun_terbit'],
          );
        }).toList();

        return dendaList;
      } else {
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load denda');
    }
  }

  late Future<List<Peminjaman>> peminjamanFuture;
  late Future<List<Denda>> dendaFuture;

  @override
  void initState() {
    super.initState();
    peminjamanFuture = fetchPeminjaman();
    dendaFuture = fetchDenda();
  }

  Future<void> onRefresh() async {
    setState(() {
      peminjamanFuture = fetchPeminjaman();
      dendaFuture = fetchDenda();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
         physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                                    "Peminjaman",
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
                                      maxLines: 1,
                                      "Menampilkan jadwal",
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
                                      "Peminjaman dan ulasanmu",
                                      maxLines: 1,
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
                    bottom: -12, // Adjust this value as needed
                    child: ClipRect(
                      child: SvgPicture.asset(
                        "assets/svg/calendar.svg",
                        width: MediaQuery.of(context).size.width * 0.37,
                        height: MediaQuery.of(context).size.width * 0.37,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 18),
              height: 40,
              child: ListView.builder(
                itemCount: categories.length,
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  bool isSelected = selectedCategory == categories[index];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = categories[index];
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.only(right: 12),
                          child: Text(
                            categories[index],
                            style: GoogleFonts.poppins(
                              color: isSelected ? Colors.black87 : Colors.grey,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        SizedBox(height: 3),
                        isSelected
                            ? AnimatedContainer(
                                duration: Duration(milliseconds: 300),
                                height: 4,
                                width: 16,
                                decoration: BoxDecoration(
                                  color: kBiru,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              )
                            : Container(),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            buildListViewForCategory(selectedCategory)
          ],
        ),
      ),
    );
  }

  Widget buildListViewForCategory(String category) {
    switch (category) {
      case "Terjadwal":
        return FutureBuilder<List<Peminjaman>>(
          future:
              fetchPeminjaman(statusPeminjaman: ['pending', 'allowed', 'late']),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 18),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Shimmer.fromColors(
                    baseColor:
                        Colors.grey[300]!, // Base color of the shimmer effect
                    highlightColor: Colors
                        .grey[100]!, // Highlight color of the shimmer effect
                    child: Container(
                      height: 113,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Color(0xffEFEFEF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            color: kText.withOpacity(0.05),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      margin: EdgeInsets.only(bottom: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            'assets/img/default.png'),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 150,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 100,
                                          height: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 50,
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 21,
                                  child: Row(
                                    children: [
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 60,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 5,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 60,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 40,
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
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
                      left: MediaQuery.of(context).size.width / 4,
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
                          "Peminjaman Kosong",
                          style: GoogleFonts.getFont('Montserrat',
                              textStyle: TextStyle(
                                  color: kBiru,
                                  fontWeight: FontWeight.w600,
                                  fontSize: MediaQuery.of(context).size.width *
                                      0.044)),
                        ),
                      ],
                    ));
              }
              final peminjamanList = snapshot.data;
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 18),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: peminjamanList!.length,
                itemBuilder: (context, index) {
                  final peminjaman = peminjamanList[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                DetailPeminjamanScreen(detail: peminjaman)),
                      );
                    },
                    child: Container(
                      height: 113,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Color(0xffEFEFEF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            color: kText.withOpacity(0.05),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      margin: EdgeInsets.only(
                        bottom: 15,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            'assets/img/default.png'),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 8,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Peminjaman ${peminjaman.jumlahBuku} Buku",
                                        maxLines: 1,
                                        style: GoogleFonts.getFont(
                                          'Poppins',
                                          textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.028,
                                            fontWeight: FontWeight.w600,
                                            color: kText,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "${peminjaman.kodePeminjaman}",
                                        maxLines: 1,
                                        style: GoogleFonts.getFont(
                                          'Poppins',
                                          textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.028,
                                            fontWeight: FontWeight.w500,
                                            color: kText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              getStatusRow(peminjaman.statusPeminjaman),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 21,
                                  child: Row(
                                    children: [
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        margin: EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          color: Color(0xffEFEFEF)
                                              .withOpacity(0.6),
                                        ),
                                        child: Center(
                                          child: Text(
                                            peminjaman.tanggalPeminjaman,
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 2),
                                        margin: EdgeInsets.only(right: 5),
                                        child: Center(
                                          child: Text(
                                            "-",
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        margin: EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          color: Color(0xffEFEFEF)
                                              .withOpacity(0.6),
                                        ),
                                        child: Center(
                                          child: Text(
                                            peminjaman.tanggalPengembalian,
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                margin: EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: Color(0xffEFEFEF).withOpacity(0.6),
                                      width: 1),
                                ),
                                child: Center(
                                  child: Text(
                                    peminjaman.createdAt != null
                                        ? DateFormat('yyyy').format(
                                            DateTime.parse(
                                                peminjaman.createdAt!))
                                        : '',
                                    maxLines: 1,
                                    style: GoogleFonts.getFont(
                                      'Poppins',
                                      textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.028,
                                        fontWeight: FontWeight.w500,
                                        color: kText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          },
        );

      case "Riwayat Peminjaman":
        return FutureBuilder<List<Peminjaman>>(
          future: fetchPeminjaman(
              statusPeminjaman: ['returned', 'rejected', 'cancelled']),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 18),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Shimmer.fromColors(
                    baseColor:
                        Colors.grey[300]!, // Base color of the shimmer effect
                    highlightColor: Colors
                        .grey[100]!, // Highlight color of the shimmer effect
                    child: Container(
                      height: 113,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Color(0xffEFEFEF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            color: kText.withOpacity(0.05),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      margin: EdgeInsets.only(bottom: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            'assets/img/default.png'),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 150,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 100,
                                          height: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 50,
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 21,
                                  child: Row(
                                    children: [
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 60,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 5,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 60,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 40,
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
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
                      left: MediaQuery.of(context).size.width / 4,
                      top: MediaQuery.of(context).size.height * 0.055,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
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
                          "Peminjaman Kosong",
                          style: GoogleFonts.getFont('Montserrat',
                              textStyle: TextStyle(
                                  color: kBiru,
                                  fontWeight: FontWeight.w600,
                                  fontSize: MediaQuery.of(context).size.width *
                                      0.044)),
                        ),
                      ],
                    ));
              }
              final peminjamanList = snapshot.data;
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 18),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: peminjamanList!.length,
                itemBuilder: (context, index) {
                  final peminjaman = peminjamanList[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                DetailPeminjamanScreen(detail: peminjaman)),
                      );
                    },
                    child: Container(
                      height: 113,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Color(0xffEFEFEF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            color: kText.withOpacity(0.05),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      margin: EdgeInsets.only(
                        bottom: 15,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            'assets/img/default.png'),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 8,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Peminjaman ${peminjaman.jumlahBuku} Buku",
                                        maxLines: 1,
                                        style: GoogleFonts.getFont(
                                          'Poppins',
                                          textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.028,
                                            fontWeight: FontWeight.w600,
                                            color: kText,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "${peminjaman.kodePeminjaman}",
                                        maxLines: 1,
                                        style: GoogleFonts.getFont(
                                          'Poppins',
                                          textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.028,
                                            fontWeight: FontWeight.w500,
                                            color: kText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              getStatusRowRiwayat(peminjaman.statusPeminjaman),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 21,
                                  child: Row(
                                    children: [
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        margin: EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          color: Color(0xffEFEFEF)
                                              .withOpacity(0.6),
                                        ),
                                        child: Center(
                                          child: Text(
                                            peminjaman.tanggalPeminjaman,
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 2),
                                        margin: EdgeInsets.only(right: 5),
                                        child: Center(
                                          child: Text(
                                            "-",
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        margin: EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          color: Color(0xffEFEFEF)
                                              .withOpacity(0.6),
                                        ),
                                        child: Center(
                                          child: Text(
                                            peminjaman.tanggalPengembalian,
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                margin: EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: Color(0xffEFEFEF).withOpacity(0.6),
                                      width: 1),
                                ),
                                child: Center(
                                  child: Text(
                                    peminjaman.createdAt != null
                                        ? DateFormat('yyyy').format(
                                            DateTime.parse(
                                                peminjaman.createdAt!))
                                        : '',
                                    maxLines: 1,
                                    style: GoogleFonts.getFont(
                                      'Poppins',
                                      textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.028,
                                        fontWeight: FontWeight.w500,
                                        color: kText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          },
        );

      case "Denda":
        return FutureBuilder<List<Denda>>(
          future: fetchDenda(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 18),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Shimmer.fromColors(
                    baseColor:
                        Colors.grey[300]!, // Base color of the shimmer effect
                    highlightColor: Colors
                        .grey[100]!, // Highlight color of the shimmer effect
                    child: Container(
                      height: 113,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Color(0xffEFEFEF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            color: kText.withOpacity(0.05),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      margin: EdgeInsets.only(bottom: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            'assets/img/default.png'),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 150,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 100,
                                          height: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 50,
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 21,
                                  child: Row(
                                    children: [
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 60,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 5,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 60,
                                          height: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 40,
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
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
                      left: MediaQuery.of(context).size.width / 4,
                      top: MediaQuery.of(context).size.height * 0.055,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                          "Tidak Ada Denda",
                          style: GoogleFonts.getFont('Montserrat',
                              textStyle: TextStyle(
                                  color: kBiru,
                                  fontWeight: FontWeight.w600,
                                  fontSize: MediaQuery.of(context).size.width *
                                      0.044)),
                        ),
                      ],
                    ));
              }
              final dendaList = snapshot.data;
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 18),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: dendaList!.length,
                itemBuilder: (context, index) {
                  final denda = dendaList[index];
                  String kategoridendanya;
                  String statusDendanya;
                  if (denda.kategoriDenda == 'buku_rusak') {
                    kategoridendanya = 'Buku Rusak';
                  } else if (denda.kategoriDenda == 'buku_hilang') {
                    kategoridendanya = 'Buku Hilang';
                  } else if (denda.kategoriDenda == 'telat_pengembalian') {
                    kategoridendanya = 'Telat Mengembalikan Buku';
                  } else {
                    kategoridendanya = 'Unknown';
                  }

                  if (denda.statusDenda == 'belum_lunas') {
                    statusDendanya = 'BELUM LUNAS';
                  } else if (denda.statusDenda == 'lunas') {
                    statusDendanya = 'LUNAS';
                  } else {
                    statusDendanya = 'Unknown';
                  }

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                DetailDendaScreen(detail: denda)),
                      );
                    },
                    child: Container(
                      height: 113,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Color(0xffEFEFEF).withOpacity(0.6),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 4),
                            color: kText.withOpacity(0.05),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      margin: EdgeInsets.only(
                        bottom: 15,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            'assets/img/default.png'),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 8,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Denda ${kategoridendanya}",
                                        maxLines: 1,
                                        style: GoogleFonts.getFont(
                                          'Poppins',
                                          textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.028,
                                            fontWeight: FontWeight.w600,
                                            color: kText,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "STATUS : ${statusDendanya}",
                                        maxLines: 1,
                                        style: GoogleFonts.getFont(
                                          'Poppins',
                                          textStyle: TextStyle(
                                            fontSize: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.028,
                                            fontWeight: FontWeight.w500,
                                            color: kText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              // getStatusRow(peminjaman.statusPeminjaman),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 5.5),
                                    alignment: Alignment.center,
                                    width: MediaQuery.of(context).size.width *
                                        0.15,
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            width: 0.8,
                                            color: Color(0xffCA4343)),
                                        color:
                                            Color.fromARGB(255, 247, 159, 159),
                                        borderRadius: BorderRadius.circular(
                                            MediaQuery.of(context).size.width *
                                                0.030)),
                                    child: Text(
                                      'DENDA',
                                      style: GoogleFonts.getFont("Poppins",
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.025,
                                          color: Color(0xffCA4343),
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 21,
                                  child: Row(
                                    children: [
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        margin: EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          color: Color(0xffEFEFEF)
                                              .withOpacity(0.6),
                                        ),
                                        child: Center(
                                          child: Text(
                                            denda.tanggalPeminjaman ??
                                                '2020-02-02',
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 2),
                                        margin: EdgeInsets.only(right: 5),
                                        child: Center(
                                          child: Text(
                                            "-",
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        margin: EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          color: Color(0xffEFEFEF)
                                              .withOpacity(0.6),
                                        ),
                                        child: Center(
                                          child: Text(
                                            denda.tanggalPengembalian ?? '0',
                                            maxLines: 1,
                                            style: GoogleFonts.getFont(
                                              'Poppins',
                                              textStyle: TextStyle(
                                                fontSize: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.028,
                                                fontWeight: FontWeight.w500,
                                                color: kText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                margin: EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: Color(0xffEFEFEF).withOpacity(0.6),
                                      width: 1),
                                ),
                                child: Center(
                                  child: Text(
                                    denda.createdAt != null
                                        ? DateFormat('yyyy').format(
                                            DateTime.parse(denda.createdAt!))
                                        : '',
                                    maxLines: 1,
                                    style: GoogleFonts.getFont(
                                      'Poppins',
                                      textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.028,
                                        fontWeight: FontWeight.w500,
                                        color: kText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          },
        );
      default:
        return SizedBox();
    }
  }

  Widget getStatusRow(String status) {
    Color containerColor;
    Color textColor;
    String text;
    double width;

    switch (status) {
      case 'pending':
        containerColor = const Color(0xffFFEFC6);
        textColor = const Color(0xffFFC52D);
        text = 'PENDING';
        width = 0.16;
        break;
      case 'late':
        containerColor = const Color.fromARGB(255, 247, 159, 159);
        textColor = const Color(0xffCA4343);
        text = 'TELAT';
        width = 0.14;
        break;
      case 'borrowed':
        containerColor = const Color(0xffCAE2FF);
        textColor = const Color(0xffF4381CA);
        text = 'DIPINJAM';
        width = 0.19;
        break;
      case 'allowed':
        containerColor = Colors.greenAccent;
        textColor = Colors.green;
        text = 'DITERIMA';
        width = 0.18;
        break;
      default:
        containerColor = Colors.grey;
        textColor = Colors.white;
        text = 'Unknown';
        width = 0.16;
    }
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5.5),
          alignment: Alignment.center,
          width: MediaQuery.of(context).size.width * width,
          decoration: BoxDecoration(
              border: Border.all(width: 0.8, color: textColor),
              color: containerColor,
              borderRadius: BorderRadius.circular(
                  MediaQuery.of(context).size.width * 0.030)),
          child: Text(
            text,
            style: GoogleFonts.getFont("Poppins",
                fontSize: MediaQuery.of(context).size.width * 0.025,
                color: textColor,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget getStatusRowRiwayat(String status) {
    Color containerColor;
    Color textColor;
    String text;
    double width;

    switch (status) {
      case 'cancelled':
        containerColor = const Color.fromARGB(255, 247, 159, 159);
        textColor = const Color(0xffCA4343);
        text = 'CANCELLED';
        width = 0.20;
        break;
      case 'returned':
        containerColor = Colors.grey;
        textColor = Color.fromARGB(255, 236, 235, 235);
        text = 'DIKEMBALIKAN';
        width = 0.25; //20 KALO PAKE BAHASA INGGRIS
        break;
      case 'rejected':
        containerColor = const Color.fromARGB(255, 247, 159, 159);
        textColor = const Color(0xffCA4343);
        text = 'DITOLAK';
        width = 0.18;
        break;
      default:
        containerColor = Colors.grey;
        textColor = Colors.white;
        text = 'Unknown';
        width = 0.16;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5.5),
          alignment: Alignment.center,
          width: MediaQuery.of(context).size.width * width,
          decoration: BoxDecoration(
              border: Border.all(width: 0.8, color: textColor),
              color: containerColor,
              borderRadius: BorderRadius.circular(
                  MediaQuery.of(context).size.width * 0.030)),
          child: Text(
            text,
            style: GoogleFonts.getFont("Poppins",
                fontSize: MediaQuery.of(context).size.width * 0.025,
                color: textColor,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
