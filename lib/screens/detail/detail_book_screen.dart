import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/screens/create/create_peminjaman_screen.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DetailBookScreen extends StatefulWidget {
  final Buku detail;

  const DetailBookScreen({super.key, required this.detail});

  @override
  State<DetailBookScreen> createState() => _DetailBookScreenState();
}

class _DetailBookScreenState extends State<DetailBookScreen>
    with WidgetsBindingObserver, SnackbarHelper {
  DateTime? selectedDate1;
  DateTime? selectedDate2;
  late Buku _detail;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _detail = widget.detail;
  }

  void showSnackbar(BuildContext context, String title, String message,
      Color color, Icon icon) {
    showDynamicSnackbar(context, title, message, color, icon);
  }

  Future<Map<String, dynamic>> checkKoleksiPribadi() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/check/buku/koleksi_pribadi/${_detail.buku_id}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data;
      } else {
        print(response.body);
        throw Exception('Failed to load bookmark status');
      }
    } catch (e) {
      throw Exception('An error occurred while fetching data: $e');
    }
  }

  Future<void> tambahKoleksiPribadi() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final Uri url = Uri.parse('$apiUrl/add/koleksi_pribadi?limit=5');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'buku_id': _detail.buku_id.toString()}),
      );

      if (response.statusCode == 200) {
        print('Book added to personal collection successfully');
        setState(() {});
        // checkKoleksiPribadi();
        showSnackbar(
          context,
          'Success!',
          'Buku berhasil ditambahkan kedalam koleksi pribadi',
          Colors.blue,
          const Icon(
            LucideIcons.checkCircle2,
            size: 26.0,
            color: kBiru,
          ),
        );
      } else {
        throw Exception('Failed to add book to personal collection');
      }
    } catch (error) {
      print('Error adding book to personal collection: $error');
      throw error;
    }
  }

  Future<void> hapusKoleksiPribadi(int bukuId) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final Uri url = Uri.parse('$apiUrl/delete/koleksi_pribadi/$bukuId');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // checkKoleksiPribadi();?
        setState(() {});
        showSnackbar(
          context,
          'Success!',
          'Buku berhasil dihapus dari koleksi pribadi',
          Colors.blue,
          const Icon(
            LucideIcons.checkCircle2,
            size: 26.0,
            color: kBiru,
          ),
        );

        print('Book removed from personal collection successfully');
      } else {
        throw Exception('Failed to remove book from personal collection');
      }
    } catch (error) {
      print('Error removing book from personal collection: $error');
      throw error;
    }
  }

  Future<List<UlasanBuku>> fetchUlasanBuku() async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      final token = sharedPreferences.getString('token');

      final response = await http.get(
        Uri.parse('$apiUrl/ulasan_buku/${_detail.buku_id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> ulasanData = jsonData['data'];

        List<UlasanBuku> ulasanBukuList =
            ulasanData.map((json) => UlasanBuku.fromJson(json)).toList();

        return ulasanBukuList;
      } else {
        throw Exception('Failed to load Ulasan Buku');
      }
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  Future<void> _showDatePicker({required int selectedButton}) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: selectedButton == 1
          ? selectedDate1 ?? DateTime.now()
          : selectedDate2 ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2050),
    );

    if (newDate != null) {
      setState(() {
        if (selectedButton == 1) {
          selectedDate1 = newDate;
        } else if (selectedButton == 2) {
          selectedDate2 = newDate;
        }
      });
    }
  }

  String _getButtonText(DateTime? selectedDate) {
    return selectedDate != null
        ? DateFormat('y/M/d').format(selectedDate)
        : 'Year/Month/Day';
  }

  bool validateDateRange(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) {
      return false;
    }
    final differenceInDays = date2.difference(date1).inDays.abs();
    return differenceInDays >= 5 && differenceInDays <= 5;
  }

  bool areInputsValid() {
    if (selectedDate1 == null) {
      showSnackbar(
        context,
        'Error!',
        'Tanggal peminjaman tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (selectedDate2 == null) {
      showSnackbar(
        context,
        'Error!',
        'Tanggal pengembalian tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (selectedDate2!.isBefore(selectedDate1!)) {
      showSnackbar(
        context,
        'Error!',
        'Tanggal pengembalian harus lebih dari peminjaman!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (!validateDateRange(selectedDate1, selectedDate2)) {
      showSnackbar(
        context,
        'Error!',
        'Masa peminjaman buku, minimal & maksimal 5 hari!',
        Colors.red,
        Icon(
          Icons.error,
          size: 26.0,
          color: Colors.white,
        ),
      );
    } else {
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 244, 244, 244),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        shadowColor: Colors.transparent,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '< Kembali',
                    style: GoogleFonts.poppins(
                      fontSize: MediaQuery.of(context).size.width * 0.0345,
                      fontWeight: FontWeight.w400,
                      color: kBiru,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ListView(children: [
        Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // COVER BUKU
                Container(
                  margin: EdgeInsets.only(top: 30),
                  height: 267,
                  width: 175,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      image: NetworkImage(storageUrl + _detail.cover),
                    ),
                  ),
                ),

                // desc
                Container(
                  margin: EdgeInsets.only(top: 50),
                  padding: EdgeInsets.symmetric(vertical: 30, horizontal: 30),
                  decoration: BoxDecoration(
                      color: kPutih,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(30))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _detail.judul,
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.038,
                                          fontWeight: FontWeight.w600,
                                          color: kText)),
                                ),
                                const SizedBox(
                                  height: 2,
                                ),
                                Text(
                                  _detail.penulis,
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.032,
                                          fontWeight: FontWeight.w500,
                                          color: kTextSubAbu)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        "Deskripsi Buku",
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.w600,
                                color: kText)),
                      ),
                      const SizedBox(
                        height: 6,
                      ),
                      Text(
                        _detail.deskripsiBuku,
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.028,
                                fontWeight: FontWeight.w500,
                                color: kTextSubAbu)),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        "Genre Buku",
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.w600,
                                color: kText)),
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Container(
                        child: Wrap(
                          direction: Axis
                              .horizontal, // Default direction is horizontal
                          spacing: 8, // Spacing between items
                          runSpacing: 8, // Spacing between rows
                          children: _detail.kategoriBuku.map((kategori) {
                            return Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(width: 0.8, color: Colors.blue),
                                color: kBiru,
                                borderRadius: BorderRadius.circular(
                                    MediaQuery.of(context).size.width * 0.020),
                              ),
                              child: Text(
                                kategori,
                                style: GoogleFonts.getFont(
                                  "Poppins",
                                  fontSize:
                                      MediaQuery.of(context).size.width * 0.028,
                                  color: kPutih,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        "Penerbit Buku",
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.w600,
                                color: kText)),
                      ),
                      const SizedBox(
                        height: 6,
                      ),
                      Text(
                        _detail.penerbit,
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.028,
                                fontWeight: FontWeight.w500,
                                color: kTextSubAbu)),
                      ),
                      Container(
                        height: 60,
                        margin: EdgeInsets.only(top: 20),
                        padding:
                            EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        decoration: BoxDecoration(
                            color: kButtonAbu,
                            borderRadius: BorderRadius.circular(9)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Rating Buku",
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.028,
                                          fontWeight: FontWeight.w500,
                                          color: kGaris)),
                                ),
                                const SizedBox(
                                  height: 2,
                                ),
                                Text(
                                  "${_detail.rating}",
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.028,
                                          fontWeight: FontWeight.w500,
                                          color: kText)),
                                ),
                              ],
                            ),
                            VerticalDivider(
                              color: kGaris,
                              thickness: 1,
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Jumlah Halaman",
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.028,
                                          fontWeight: FontWeight.w500,
                                          color: kGaris)),
                                ),
                                const SizedBox(
                                  height: 2,
                                ),
                                Text(
                                  "${_detail.jumlahHalaman} Halaman",
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.028,
                                          fontWeight: FontWeight.w500,
                                          color: kText)),
                                ),
                              ],
                            ),
                            VerticalDivider(
                              color: kGaris,
                              thickness: 1,
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Tahun Terbit",
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.028,
                                          fontWeight: FontWeight.w500,
                                          color: kGaris)),
                                ),
                                const SizedBox(
                                  height: 2,
                                ),
                                Text(
                                  "${_detail.tahunTerbit}",
                                  style: GoogleFonts.getFont('Poppins',
                                      textStyle: TextStyle(
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.028,
                                          fontWeight: FontWeight.w500,
                                          color: kText)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      Row(
                        children: [
                          Text(
                            "Ulasan User",
                            style: GoogleFonts.getFont('Poppins',
                                textStyle: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                            0.032,
                                    fontWeight: FontWeight.w600,
                                    color: kText)),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            "( ${_detail.totalUlasan} Ulasan )",
                            style: GoogleFonts.getFont('Poppins',
                                color: kBiru,
                                textStyle: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                            0.032,
                                    fontWeight: FontWeight.w600,
                                    color: kText)),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      FutureBuilder<List<UlasanBuku>>(
                        future: fetchUlasanBuku(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else {
                            final List<UlasanBuku>? ulasanBukuList =
                                snapshot.data;
                            if (ulasanBukuList == null ||
                                ulasanBukuList.isEmpty) {
                              return Center(
                                  child: Text(
                                'Belum ada ulasan untuk buku ini.',
                                style: GoogleFonts.getFont('Poppins',
                                    color: kBiru,
                                    textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.032,
                                        fontWeight: FontWeight.w600,
                                        color: kText)),
                              ));
                            }
                            return ListView.separated(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemCount: ulasanBukuList.length,
                              itemBuilder: (context, index) {
                                final ulasanBuku = ulasanBukuList[index];
                                return Column(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: Colors.white,
                                        border: Border.all(
                                            color: Color(0xffEFEFEF)
                                                .withOpacity(0.6),
                                            width: 1),
                                        boxShadow: [
                                          BoxShadow(
                                            offset: const Offset(0, 4),
                                            color: kText.withOpacity(0.05),
                                            spreadRadius: 0,
                                          )
                                        ],
                                      ),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 18),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "${ulasanBuku.username}",
                                                        maxLines: 1,
                                                        style:
                                                            GoogleFonts.getFont(
                                                          'Poppins',
                                                          textStyle: TextStyle(
                                                            fontSize: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width *
                                                                0.028,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: kText,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        height: 5,
                                                      ),
                                                      IgnorePointer(
                                                        ignoring: true,
                                                        child:
                                                            RatingBar.builder(
                                                          initialRating: double
                                                              .parse(ulasanBuku
                                                                      .rating
                                                                      .toString() ??
                                                                  '0'),
                                                          minRating: 1,
                                                          direction:
                                                              Axis.horizontal,
                                                          allowHalfRating: true,
                                                          itemCount: 5,
                                                          itemSize: 15,
                                                          itemPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      1.0),
                                                          itemBuilder:
                                                              (context, _) =>
                                                                  Icon(
                                                            Icons.star,
                                                            color: kBiru,
                                                          ),
                                                          onRatingUpdate:
                                                              (rating) {},
                                                        ),
                                                      )
                                                    ],
                                                  )
                                                ],
                                              ),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal: 8),
                                                        margin: EdgeInsets.only(
                                                            right: 5),
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                          border: Border.all(
                                                              color: Color(
                                                                      0xffEFEFEF)
                                                                  .withOpacity(
                                                                      0.6),
                                                              width: 1),
                                                        ),
                                                        child: Center(
                                                          child: Text(
                                                            ulasanBuku.createdAt !=
                                                                    null
                                                                ? DateFormat(
                                                                        'yyyy')
                                                                    .format(DateTime.parse(
                                                                        ulasanBuku
                                                                            .createdAt!))
                                                                : '',
                                                            maxLines: 1,
                                                            style: GoogleFonts
                                                                .getFont(
                                                              'Poppins',
                                                              textStyle:
                                                                  TextStyle(
                                                                fontSize: MediaQuery.of(
                                                                            context)
                                                                        .size
                                                                        .width *
                                                                    0.028,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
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
                                            ],
                                          ),
                                          Divider(
                                            height: 30,
                                            color: kButtonAbu,
                                            thickness: 2,
                                          ),
                                          SizedBox(
                                            child: Wrap(
                                              direction: Axis.horizontal,
                                              children: [
                                                Text(
                                                  "${ulasanBuku.ulasan}",
                                                  style: GoogleFonts.getFont(
                                                    'Poppins',
                                                    textStyle: TextStyle(
                                                      fontSize:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width *
                                                              0.028,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: kText,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8),
                                                margin:
                                                    EdgeInsets.only(right: 5),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                      color: Color(0xffEFEFEF)
                                                          .withOpacity(0.6),
                                                      width: 1),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    ulasanBuku.createdAt != null
                                                        ? DateFormat(
                                                                'dd-mm-yyyy')
                                                            .format(DateTime
                                                                .parse(ulasanBuku
                                                                    .createdAt!))
                                                        : '',
                                                    maxLines: 1,
                                                    style: GoogleFonts.getFont(
                                                      'Poppins',
                                                      textStyle: TextStyle(
                                                        fontSize: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .width *
                                                            0.028,
                                                        fontWeight:
                                                            FontWeight.w500,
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
                                    // Container(
                                    //   child: ListTile(
                                    //     title: Text(ulasanBuku.judul ?? 'yailah'),
                                    //     subtitle: Column(
                                    //       crossAxisAlignment:
                                    //           CrossAxisAlignment.start,
                                    //       children: [
                                    //         Text('Rating: ${ulasanBuku.rating}'),
                                    //         Text(
                                    //             'Username: ${ulasanBuku.username}'),
                                    //         Text('Ulasan: ${ulasanBuku.ulasan}'),
                                    //         Text(
                                    //             'Created At: ${ulasanBuku.createdAt}'),
                                    //       ],
                                    //     ),
                                    //   ),
                                    // )
                                  ],
                                );
                              },
                            );
                          }
                        },
                      ),

                      //BUTTON
                      Visibility(
                        visible: _detail.isBorrowedByUser != true &&
                            _detail.waitingPeminjaman == false && _detail.isEnableToBorrow == true,
                        child: Container(
                          height: 50,
                          margin: EdgeInsets.only(top: 30),
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                builder: ((context) {
                                  return StatefulBuilder(
                                    builder: (BuildContext context,
                                        StateSetter setState) {
                                      return Container(
                                        height: 320,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(20)),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                            vertical: 20, horizontal: 20),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Tanggal Peminjaman",
                                                  style: GoogleFonts.getFont(
                                                      'Poppins',
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width *
                                                              0.034,
                                                      color: kText),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: 15,
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                await _showDatePicker(
                                                    selectedButton: 1);
                                                setState(
                                                    () {}); // Update the widget tree to reflect the new selected date
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 20,
                                                    horizontal: 20),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                      color: kText, width: 1),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      _getButtonText(
                                                          selectedDate1),
                                                      style:
                                                          GoogleFonts.getFont(
                                                        'Poppins',
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .width *
                                                            0.028,
                                                        color: kText,
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    Icon(
                                                      LucideIcons.calendarDays,
                                                      color: kBiru,
                                                      size: 18,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: 20,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Tanggal Pengembalian",
                                                  style: GoogleFonts.getFont(
                                                      'Poppins',
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width *
                                                              0.034,
                                                      color: kText),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: 15,
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                await _showDatePicker(
                                                    selectedButton: 2);
                                                setState(
                                                    () {}); // Update the widget tree to reflect the new selected date
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 20,
                                                    horizontal: 20),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                      color: kText, width: 1),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      _getButtonText(
                                                          selectedDate2),
                                                      style:
                                                          GoogleFonts.getFont(
                                                        'Poppins',
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .width *
                                                            0.028,
                                                        color: kText,
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    Icon(
                                                      LucideIcons.calendarDays,
                                                      color: kBiru,
                                                      size: 18,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Container(
                                              height: 50,
                                              margin: EdgeInsets.only(top: 20),
                                              width: double.infinity,
                                              child: TextButton(
                                                onPressed: () {
                                                  if (areInputsValid()) {
                                                    final createArgs = {
                                                      'tanggal_peminjaman':
                                                          selectedDate1,
                                                      'tanggal_pengembalian':
                                                          selectedDate2,
                                                      'judul': _detail.judul,
                                                      'buku_id':
                                                          _detail.buku_id,
                                                      'tahun_terbit':
                                                          _detail.tahunTerbit,
                                                      'penerbit':
                                                          _detail.penerbit,
                                                      'penulis':
                                                          _detail.penulis,
                                                      'cover': _detail.cover,
                                                    };
                                                    print(createArgs);
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            CreatePeminjamanScreen(
                                                          arguments: createArgs,
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                },
                                                style: TextButton.styleFrom(
                                                    backgroundColor: kBiru,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        15))),
                                                child: Text(
                                                  "Buat Jadwal",
                                                  style: GoogleFonts.getFont(
                                                      'Poppins',
                                                      textStyle: TextStyle(
                                                          fontSize: MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .width *
                                                              0.039,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: kPutih)),
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                }),
                              );
                            },
                            style: TextButton.styleFrom(
                                backgroundColor: kBiru,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15))),
                            child: Text(
                              "Pinjam Sekarang",
                              style: GoogleFonts.getFont('Poppins',
                                  textStyle: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                              0.039,
                                      fontWeight: FontWeight.w600,
                                      color: kPutih)),
                            ),
                          ),
                        ),
                      ),

                      Visibility(
                          visible: _detail.waitingPeminjaman == true,
                          child: Container(
                            height: 50,
                            margin: EdgeInsets.only(top: 30),
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      side: BorderSide(color: kBiru))),
                              child: Text(
                                "Proses Peminjaman",
                                style: GoogleFonts.getFont('Poppins',
                                    textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.039,
                                        fontWeight: FontWeight.w600,
                                        color: kBiru)),
                              ),
                            ),
                          )),

                      Visibility(
                          visible: _detail.isBorrowedByUser == true,
                          child: Container(
                            height: 50,
                            margin: EdgeInsets.only(top: 30),
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      side: BorderSide(color: kBiru))),
                              child: Text(
                                "Telah Dipinjam",
                                style: GoogleFonts.getFont('Poppins',
                                    textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.039,
                                        fontWeight: FontWeight.w600,
                                        color: kBiru)),
                              ),
                            ),
                          )),

                      Visibility(
                          visible: _detail.isEnableToBorrow == false,
                          child: Container(
                            height: 50,
                            margin: EdgeInsets.only(top: 30),
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      side: BorderSide(color: kBiru))),
                              child: Text(
                                "Buku Tidak Tersedia",
                                style: GoogleFonts.getFont('Poppins',
                                    textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.039,
                                        fontWeight: FontWeight.w600,
                                        color: kBiru)),
                              ),
                            ),
                          )),
                    ],
                  ),
                )
              ],
            ),
            Positioned(
              top: 323,
              right: 30,
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: kBiru,
                  shape: BoxShape.circle,
                ),
                child: FutureBuilder(
                  future: checkKoleksiPribadi(), // Assuming you have the bukuId
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: CircularProgressIndicator(
                          color: kPutih,
                          strokeWidth: 2,
                        ),
                      );
                    } else if (snapshot.hasError) {
                      print('Error: ${snapshot.error}');
                      return Icon(
                        LucideIcons.x,
                        color: kPutih,
                      );
                    } else {
                      final bool isInCollection =
                          snapshot.data?['is_in_collection'];

                      return IconButton(
                        onPressed: () async {
                          if (isInCollection) {
                            await hapusKoleksiPribadi(_detail.id);
                          } else {
                            await tambahKoleksiPribadi();
                          }
                        },
                        icon: Icon(
                          isInCollection
                              ? Icons.bookmark_added_sharp
                              : Icons.bookmark_outline_rounded,
                        ),
                        color: kPutih,
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        )
      ]),
    );
  }
}
