import 'package:flutter/material.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/layout/main_layout.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CreatePeminjamanScreen extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const CreatePeminjamanScreen({super.key, required this.arguments});

  @override
  State<CreatePeminjamanScreen> createState() => _CreatePeminjamanScreenState();
}

class _CreatePeminjamanScreenState extends State<CreatePeminjamanScreen>
    with WidgetsBindingObserver, SnackbarHelper {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  void showSnackbar(BuildContext context, String title, String message,
      Color color, Icon icon) {
    showDynamicSnackbar(context, title, message, color, icon);
  }

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> storePeminjaman() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  final token = sharedPreferences.getString('token');
  final Uri url = Uri.parse('$apiUrl/store/peminjaman_buku');

  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'buku_id': widget.arguments['buku_id'],
        'tanggal_peminjaman':
            formatDate(widget.arguments['tanggal_peminjaman']),
        'tanggal_pengembalian':
            formatDate(widget.arguments['tanggal_pengembalian']),
      }),
    );

    if (response.statusCode == 200) {
      print('Book added to personal collection successfully');
      showSnackbar(
        context,
        'Success!',
        'Jadwal peminjaman berhasil dibuat!',
        Colors.blue,
        const Icon(
          LucideIcons.checkCircle2,
          size: 26.0,
          color: kBiru,
        ),
      );
    } else {
      // Print response body and headers when an error occurs
      print('Error status code: ${response.statusCode}');
      print('Error response body: ${response.body}');
      print('Error response headers: ${response.headers}');
      throw Exception('Error');
    }
  } catch (error) {
    print('Error : $error');
    throw error;
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
            const Spacer(),
            Align(
              alignment: Alignment.center,
              child: Icon(
                LucideIcons.bookOpen,
                size: MediaQuery.of(context).size.width * 0.06,
                color: kBiru,
              ),
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.only(left: 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 40,
                        width: 2,
                        color: kBiru,
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Buat Jadwal Peminjaman Buku",
                            maxLines: 1,
                            style: GoogleFonts.getFont(
                              'Poppins',
                              textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.034,
                                fontWeight: FontWeight.w600,
                                color: kText,
                              ),
                            ),
                          ),
                          Text(
                            "Data yang telah dikirim akan diproses oleh admin",
                            maxLines: 1,
                            style: GoogleFonts.getFont(
                              'Poppins',
                              textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.028,
                                fontWeight: FontWeight.w500,
                                color: kText,
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 15.0,
            ),

            Container(
              margin: EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                  border: Border.all(color: kButtonAbu, width: 2),
                  borderRadius: BorderRadius.circular(10)),
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Tanggal Peminjaman",
                          style: GoogleFonts.getFont('Poppins',
                              color: kTextAbu,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          "${widget.arguments['tanggal_peminjaman']!.day}-${widget.arguments['tanggal_peminjaman']!.month}-${widget.arguments['tanggal_peminjaman']!.year}",
                          style: GoogleFonts.getFont('Poppins',
                              color: Colors.black,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 5.0,
                  ),
                  Divider(color: kButtonAbu, thickness: 2),
                  const SizedBox(
                    height: 5.0,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Tanggal Pengembalian",
                          style: GoogleFonts.getFont('Poppins',
                              color: kTextAbu,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          "${widget.arguments['tanggal_pengembalian']!.day}-${widget.arguments['tanggal_pengembalian']!.month}-${widget.arguments['tanggal_pengembalian']!.year}",
                          style: GoogleFonts.getFont('Poppins',
                              color: Colors.black,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 15.0,
            ),
            //buku diforeach kalo rame ya
            Container(
              height: 113,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                border:
                    Border.all(color: kButtonAbu.withOpacity(0.6), width: 2),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 4),
                    color: kText.withOpacity(0.05),
                    spreadRadius: 0,
                  )
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              margin: EdgeInsets.only(bottom: 15, left: 18, right: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              image: DecorationImage(
                                fit: BoxFit.cover,
                                image: NetworkImage(storageUrl+ widget.arguments['cover']),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 8,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${widget.arguments['judul']}",
                                maxLines: 1,
                                style: GoogleFonts.getFont(
                                  'Poppins',
                                  textStyle: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                            0.028,
                                    fontWeight: FontWeight.w600,
                                    color: kText,
                                  ),
                                ),
                              ),
                              Text(
                                "${widget.arguments['penulis']}",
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
                            ],
                          )
                        ],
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
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  margin: EdgeInsets.only(right: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: Color(0xffEFEFEF).withOpacity(0.6),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "${widget.arguments['penerbit']}",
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
                              ],
                            )),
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
                            "${widget.arguments['tahun_terbit']}",
                            maxLines: 1,
                            style: GoogleFonts.getFont(
                              'Poppins',
                              textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.028,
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

            Container(
              padding: EdgeInsets.only(right: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: kBiru),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Kembali',
                        style: GoogleFonts.poppins(
                          fontSize: MediaQuery.of(context).size.width * 0.034,
                          fontWeight: FontWeight.w500,
                          color: kBiru,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      storePeminjaman().then((value) {
                        Future.delayed(Duration(seconds: 3), () {
                         Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (m) =>  MainLayout()));
                          
                        });
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      backgroundColor: kBiru,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: kBiru),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Kirim',
                      style: GoogleFonts.poppins(
                        fontSize: MediaQuery.of(context).size.width * 0.034,
                        fontWeight: FontWeight.w500,
                        color: kPutih,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
