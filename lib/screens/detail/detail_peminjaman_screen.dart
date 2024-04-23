import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class DetailPeminjamanScreen extends StatefulWidget {
  final Peminjaman detail;
  const DetailPeminjamanScreen({super.key, required this.detail});

  @override
  State<DetailPeminjamanScreen> createState() => _DetailPeminjamanScreenState();
}

class _DetailPeminjamanScreenState extends State<DetailPeminjamanScreen>
    with WidgetsBindingObserver, SnackbarHelper {
  late Peminjaman _detail;
  double userRating = 0;

  TextEditingController keterangan_lainnya = TextEditingController();
  TextEditingController ulasan = TextEditingController();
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

  Future<void> cancelPeminjaman(int bukuId) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final Uri url = Uri.parse('$apiUrl/cancel/peminjaman_buku/$bukuId');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'keterangan_lainnya': keterangan_lainnya.text,
        }),
      );

      if (response.statusCode == 200) {
        // checkKoleksiPribadi();?
        setState(() {});
        showSnackbar(
          context,
          'Success!',
          'Peminjaman berhasil dicancel!',
          Colors.blue,
          const Icon(
            LucideIcons.checkCircle2,
            size: 26.0,
            color: kBiru,
          ),
        );

        print('Berhasil cancel peminjaman!');
      } else {
        throw Exception('Failed to cancel');
      }
    } catch (error) {
      print('Error cancelling: $error');
      throw error;
    }
  }

  Future<void> updatePeminjaman(int bukuId) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final Uri url = Uri.parse('$apiUrl/update/peminjaman_buku/$bukuId');

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['_method'] = 'PUT';
      request.fields['tanggal_peminjaman'] =
          selectedDate1?.toIso8601String() ?? DateTime.now().toIso8601String();
      request.fields['tanggal_pengembalian'] =
          selectedDate2?.toIso8601String() ?? DateTime.now().toIso8601String();

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        setState(() {});
        showSnackbar(
          context,
          'Success!',
          'Peminjaman berhasil diupdate!',
          Colors.blue,
          const Icon(
            LucideIcons.checkCircle2,
            size: 26.0,
            color: kBiru,
          ),
        );

        print('Berhasil update peminjaman!');
      } else {
        print('Update request failed with status code: ${response.statusCode}');
        print('Response body: $responseData');
        throw Exception('Failed to update peminjaman');
      }
    } catch (error) {
      print('Error updating peminjaman: $error');
      throw error;
    }
  }

  Future<void> storeUlasanBuku(int bukuId) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final Uri url = Uri.parse('$apiUrl/store/ulasan_buku');

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['ulasan'] = ulasan.text;
      request.fields['buku_id'] = _detail.bukuId.toString();
      request.fields['rating'] = userRating.toString();

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        setState(() {});
        showSnackbar(
          context,
          'Success!',
          'Ulasan berhasil dibuat!',
          Colors.blue,
          const Icon(
            LucideIcons.checkCircle2,
            size: 26.0,
            color: kBiru,
          ),
        );
      } else {
        print('Update request failed with status code: ${response.statusCode}');
        print('Response body: $responseData');
        throw Exception('Failed to ulasan');
      }
    } catch (error) {
      print('Error : $error');
      throw error;
    }
  }

  bool areInputsValid() {
    if (keterangan_lainnya.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Alasan pembatalan tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else {
      return true;
    }
    return false;
  }

  void showSnackbar(BuildContext context, String title, String message,
      Color color, Icon icon) {
    showDynamicSnackbar(context, title, message, color, icon);
  }

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  DateTime? selectedDate1;
  DateTime? selectedDate2;
  Future<void> _showDatePicker({required int selectedButton}) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: selectedButton == 1
          ? selectedDate1 ?? DateTime.now()
          : selectedDate2 ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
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

  bool areInputsValid2() {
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
    } else {
      return true;
    }
    return false;
  }

  bool areInputsValid3() {
    if (ulasan.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Deskripsi ulasan tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (userRating == null || userRating == '') {
      showSnackbar(
        context,
        'Error!',
        'Rating tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                            "Detail Jadwal Peminjaman Buku",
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
                            "Berikut merupakan informasi detail dari peminjaman",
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
                          "Kode Peminjaman",
                          style: GoogleFonts.getFont('Poppins',
                              color: kTextAbu,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          "${_detail.kodePeminjaman}",
                          // "${_detail.tanggalPeminjaman!.day}-${_detail.tanggalPeminjaman!.month}-${_detail.tanggalPeminjaman!.year}",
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
                          "Status Peminjaman",
                          style: GoogleFonts.getFont('Poppins',
                              color: kTextAbu,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          "${_detail.statusPeminjaman}",
                          // "${_detail.tanggalPeminjaman!.day}-${_detail.tanggalPeminjaman!.month}-${_detail.tanggalPeminjaman!.year}",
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
                          "Tanggal Peminjaman",
                          style: GoogleFonts.getFont('Poppins',
                              color: kTextAbu,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.028,
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          _detail.tanggalPeminjaman != null
                              ? DateFormat('dd-MM-yyyy').format(
                                  DateTime.parse(_detail.tanggalPeminjaman!))
                              : '',
                          // "${_detail.tanggalPeminjaman!.day}-${_detail.tanggalPeminjaman!.month}-${_detail.tanggalPeminjaman!.year}",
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
                          _detail.tanggalPengembalian != null
                              ? DateFormat('dd-MM-yyyy').format(
                                  DateTime.parse(_detail.tanggalPengembalian!))
                              : '',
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
                                image: NetworkImage(storageUrl + _detail.cover),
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
                                _detail.judul,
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
                                _detail.penulis,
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
                                      _detail.penerbit,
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
                            _detail.createdAt != null
                                ? DateFormat('yyyy')
                                    .format(DateTime.parse(_detail.createdAt!))
                                : '',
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

            Visibility(
              visible: _detail.statusPeminjaman == 'pending',
              child: Container(
                padding: EdgeInsets.only(right: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          enableDrag: true,
                          context: context,
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: ((context) {
                            return StatefulBuilder(
                              builder:
                                  (BuildContext context, StateSetter setState) {
                                return Container(
                                  height:
                                      MediaQuery.of(context).size.height / 2,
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
                                            "Alasan Pembatalan",
                                            style: GoogleFonts.getFont(
                                                'Poppins',
                                                fontWeight: FontWeight.w700,
                                                fontSize: MediaQuery.of(context)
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
                                      TextFormField(
                                        controller: keterangan_lainnya,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: kText,
                                        ),
                                        keyboardType: TextInputType.text,
                                        maxLines: 4,
                                        scrollPhysics: const ScrollPhysics(),
                                        decoration: InputDecoration(
                                          hintText:
                                              'Alasan Pembatalan Peminjaman',
                                          hintStyle: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: kText,
                                          ),
                                          alignLabelWithHint: true,
                                          filled: true,
                                          fillColor: Colors.transparent,
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                              color: Colors.black,
                                              width: 1,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(13),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            borderSide: const BorderSide(
                                              color: Color.fromRGBO(
                                                  182, 182, 182, 1),
                                              width: 1,
                                            ),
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
                                              cancelPeminjaman(
                                                      _detail.peminjaman_id)
                                                  .then((value) {
                                                Future.delayed(
                                                    Duration(seconds: 3), () {
                                                  Navigator.pop(context);
                                                  Navigator.pop(context);
                                                  setState(() {});
                                                });
                                              });
                                            }
                                          },
                                          style: TextButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          15))),
                                          child: Text(
                                            "Cancel Peminjaman",
                                            style: GoogleFonts.getFont(
                                                'Poppins',
                                                textStyle: TextStyle(
                                                    fontSize:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.039,
                                                    fontWeight: FontWeight.w600,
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Cancel Peminjaman',
                          style: GoogleFonts.poppins(
                            fontSize: MediaQuery.of(context).size.width * 0.034,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: ((context) {
                            return StatefulBuilder(
                              builder:
                                  (BuildContext context, StateSetter setState) {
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
                                                fontWeight: FontWeight.w700,
                                                fontSize: MediaQuery.of(context)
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
                                              vertical: 20, horizontal: 20),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                                color: kText, width: 1),
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                _getButtonText(selectedDate1),
                                                style: GoogleFonts.getFont(
                                                  'Poppins',
                                                  fontWeight: FontWeight.w600,
                                                  fontSize:
                                                      MediaQuery.of(context)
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
                                                fontWeight: FontWeight.w700,
                                                fontSize: MediaQuery.of(context)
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
                                              vertical: 20, horizontal: 20),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                                color: kText, width: 1),
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                _getButtonText(selectedDate2),
                                                style: GoogleFonts.getFont(
                                                  'Poppins',
                                                  fontWeight: FontWeight.w600,
                                                  fontSize:
                                                      MediaQuery.of(context)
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
                                            if (areInputsValid2()) {
                                              updatePeminjaman(
                                                      _detail.peminjaman_id)
                                                  .then((value) {
                                                Future.delayed(
                                                    Duration(seconds: 3), () {
                                                  Navigator.pop(context);
                                                  Navigator.pop(context);
                                                  setState(() {});
                                                });
                                              });
                                            }
                                          },
                                          style: TextButton.styleFrom(
                                              backgroundColor: kBiru,
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          15))),
                                          child: Text(
                                            "Edit Jadwal",
                                            style: GoogleFonts.getFont(
                                                'Poppins',
                                                textStyle: TextStyle(
                                                    fontSize:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.039,
                                                    fontWeight: FontWeight.w600,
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
                        'Edit',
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
            ),
            Visibility(
              visible: _detail.statusPeminjaman == 'rejected' ||
                  _detail.statusPeminjaman == 'cancelled',
              child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20, top: 5, right: 20),
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      border: Border.all(color: kButtonAbu, width: 3),
                      borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Alasan Penolakan / Cancel",
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.w600,
                                color: Colors.red)),
                      ),
                      const SizedBox(
                        height: 6,
                      ),
                      Text(
                        _detail.keteranganLainnya ?? 'Tidak ada keterangan',
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.028,
                                fontWeight: FontWeight.w500,
                                color: kText)),
                      ),
                    ],
                  )),
            ),

            Visibility(
              visible: _detail.statusPeminjaman == 'allowed',
              child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20, top: 5, right: 20),
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      border: Border.all(color: kButtonAbu, width: 3),
                      borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Peminjaman Diterima!",
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.w600,
                                color: kBiru)),
                      ),
                      const SizedBox(
                        height: 6,
                      ),
                      Text(
                        "Jadwal peminjaman buku telah diterima. Silahkan datang ke perpustakaan untuk menerima buku yang telah diterima untuk dipinjam.",
                        style: GoogleFonts.getFont('Poppins',
                            textStyle: TextStyle(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.028,
                                fontWeight: FontWeight.w500,
                                color: kBiru)),
                      ),
                    ],
                  )),
            ),

            Visibility(
                visible: _detail.hasReviewed == false &&
                    _detail.statusPeminjaman == 'returned',
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Rating Buku",
                            style: GoogleFonts.getFont('Poppins',
                                fontWeight: FontWeight.w700,
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.034,
                                color: kText),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      RatingBar.builder(
                        initialRating: 0,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemSize: 25,
                        itemPadding:
                            const EdgeInsets.symmetric(horizontal: 1.0),
                        itemBuilder: (context, _) => Icon(
                          Icons.star,
                          color: kBiru,
                        ),
                        onRatingUpdate: (rating) {
                          // Update the userRating variable with the new rating value
                          setState(() {
                            userRating = rating;
                          });
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      TextFormField(
                        controller: ulasan,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: kText,
                        ),
                        keyboardType: TextInputType.text,
                        maxLines: 4,
                        scrollPhysics: const ScrollPhysics(),
                        decoration: InputDecoration(
                          hintText:
                              'Berikan ulasanmu setelah meminjam buku ini!',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            color: kTextAbu,
                          ),
                          alignLabelWithHint: true,
                          filled: true,
                          fillColor: Colors.transparent,
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: Color.fromRGBO(182, 182, 182, 1),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 50,
                        margin: EdgeInsets.only(top: 20),
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            if (areInputsValid3()) {
                              storeUlasanBuku(_detail.bukuId);
                              Navigator.pop(context);
                              Navigator.pop(context);
                            }
                          },
                          style: TextButton.styleFrom(
                              backgroundColor: kBiru,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15))),
                          child: Text(
                            "Kirim Ulasan",
                            style: GoogleFonts.getFont('Poppins',
                                textStyle: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                            0.039,
                                    fontWeight: FontWeight.w600,
                                    color: kPutih)),
                          ),
                        ),
                      )
                    ],
                  ),
                ))
          ],
        ),
      ),
    );
  }
}
