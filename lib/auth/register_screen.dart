import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamustra_mobile/auth/login_screen.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:hamustra_mobile/layout/main_layout.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'dart:io';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with WidgetsBindingObserver, SnackbarHelper {
  TextEditingController nama_lengkap = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController alamat = TextEditingController();
  TextEditingController no_telepon = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController tanggal_lahir = TextEditingController();
  TextEditingController second_password = TextEditingController();
  String? selectedValue;
  DateTime? _tanggalLahir;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void showSnackbar(BuildContext context, String title, String message,
      Color color, Icon icon) {
    showDynamicSnackbar(context, title, message, color, icon);
  }

  final List<String> jenisKelamin = [
    'Laki-laki',
    'Perempuan',
  ];

  Future<void> _tanggalLahirPicker() async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (newDate != null) {
      setState(() {
        _tanggalLahir = newDate;
      });
    }
  }

  Future registrasiUser() async {
    var uri = Uri.parse(apiUrl + '/register-api');

    http.MultipartRequest request = new http.MultipartRequest('POST', uri)
      ..fields['nama_lengkap'] = nama_lengkap.text
      ..fields['jenis_kelamin'] = selectedValue ?? ''
      ..fields['tanggal_lahir'] =
          _tanggalLahir != null ? formatDate(_tanggalLahir!) : ''
      ..fields['no_telepon'] = no_telepon.text
      ..fields['email'] = email.text
      ..fields['alamat'] = alamat.text
      ..fields['username'] = username.text
      ..fields['password'] = password.text;

    try {
      http.StreamedResponse response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        print(responseData);
      } else {
        print('Error response:' + responseData);
        showSnackbar(
          context,
          'Error!',
          'Error! terjadi sesuatu masalah.',
          Colors.red,
          const Icon(
            LucideIcons.xCircle,
            size: 26.0,
            color: kTextBlocker,
          ),
        );
        return false;
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  bool areInputsValid() {
    if (nama_lengkap.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Nama lengkap tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (selectedValue == null || selectedValue == '') {
      showSnackbar(
        context,
        'Error!',
        'Jenis kelamin tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (_tanggalLahir == null) {
      showSnackbar(
        context,
        'Error!',
        'Tanggal lahir tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (no_telepon.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Nomor telepon tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (no_telepon.text.length < 11) {
      showSnackbar(
        context,
        'Error!',
        'Nomor telepon harus terdiri dari minimal 11 karakter!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (email.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Alamat email tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (alamat.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Alamat rumah tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (username.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Username tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (password.text.isEmpty) {
      showSnackbar(
        context,
        'Error!',
        'Password tidak boleh kosong!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    } else if (password.text != second_password.text) {
      showSnackbar(
        context,
        'Error!',
        'Password pertama dan kedua tidak sama!',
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
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<Step> getSteps() {
      return <Step>[
        Step(
            title: Text(
              'Informasi Pribadi User',
              style: GoogleFonts.poppins(
                fontSize: MediaQuery.of(context).size.width * 0.028,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            content: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                //NAMA_LENGKAP
                TextFormField(
                  controller: nama_lengkap,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    labelText: 'Nama Lengkap',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                // JENIS KELAMIN
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 16, horizontal: 15),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                  ),
                  hint: Text(
                    'Pilih Jenis Kelamin',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                  items: jenisKelamin
                      .map((item) => DropdownMenuItem<String>(
                            value: item,
                            child: Container(
                              padding: const EdgeInsets.all(
                                  8.0), // Add your desired padding value
                              child: Row(
                                children: [
                                  const SizedBox(width: 10),
                                  Text(
                                    item,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: kText,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                  validator: (value) {
                    if (value == null) {
                      return 'Pilih jenis cuti.';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      selectedValue = value!;
                    });
                  },
                  onSaved: (value) {
                    selectedValue = value.toString();
                  },
                  selectedItemBuilder: (BuildContext context) {
                    return jenisKelamin.map<Widget>((String item) {
                      return Text(
                        item,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: kText,
                        ),
                      );
                    }).toList();
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                // TANGGAL LAHIR
                InkWell(
                  onTap: _tanggalLahirPicker, // Function to call when tapped
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 18, horizontal: 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black, width: 1),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _tanggalLahir != null
                              ? "${_tanggalLahir!.year}-${_tanggalLahir!.month}-${_tanggalLahir!.day}"
                              : 'Tanggal Lahir',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: kText,
                          ),
                        ),
                        Spacer(),
                        Icon(
                          LucideIcons.calendar,
                          color: Colors.black,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )),
        Step(
            title: Text(
              'Informasi Kontak User',
              style: GoogleFonts.poppins(
                fontSize: MediaQuery.of(context).size.width * 0.028,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            content: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),

                //Nomor Telepon
                TextFormField(
                  controller: no_telepon,
                  keyboardType: TextInputType.phone,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    labelText: 'Nomor Telepon',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),

                // Email Address
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    labelText: 'Alamat Email',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                TextFormField(
                  controller: alamat,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  keyboardType: TextInputType.text,
                  maxLines: 4,
                  scrollPhysics: const ScrollPhysics(),
                  decoration: InputDecoration(
                    labelText: 'Alamat Rumah',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                    // hintText: 'Alamat Rumah',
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
              ],
            )),
        Step(
            title: Text(
              'Buat Akun User',
              style: GoogleFonts.poppins(
                fontSize: MediaQuery.of(context).size.width * 0.028,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            content: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),

                //Username
                TextFormField(
                  controller: username,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    labelText: 'Username',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),

                // Password
                TextFormField(
                  controller: password,
                  obscureText: true,
                  keyboardType: TextInputType.visiblePassword,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    labelText: 'Password',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                // Password
                TextFormField(
                  controller: second_password,
                  obscureText: true,
                  keyboardType: TextInputType.visiblePassword,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: kText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(width: 1, color: Colors.black),
                    ),
                    labelText: 'Confirmation Password',
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                  ),
                ),
              ],
            )),
      ];
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: kBiru,
      body: ListView(
        physics: AlwaysScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 200,
              height: MediaQuery.of(context).size.height * 0.15,
              alignment: Alignment.center,
              child: Image.asset(
                'assets/img/logo-white.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.only(bottom: 30),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50), topRight: Radius.circular(50)),
              color: Colors.white,
            ),
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.only(top: 20, left: 37, right: 37),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Selamat Datang!',
                            style: GoogleFonts.poppins(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.050,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Column(
                        children: [
                          Text(
                            'Tolong masukkan data anda untuk membuat akun!',
                            style: GoogleFonts.poppins(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.032,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Stepper(
                    steps: getSteps(),
                    onStepCancel: () {
                      if (_currentStep > 0) {
                        setState(() {
                          _currentStep--;
                        });
                      }
                    },
                    currentStep: _currentStep,
                    onStepContinue: () {
                      final isLastStep = _currentStep == getSteps().length - 1;
                      if (isLastStep) {
                        // Handle submit action here
                      } else {
                        setState(() {
                          _currentStep++;
                        });
                      }
                    },
                    controlsBuilder: (BuildContext context,
                        ControlsDetails controlsDetails) {
                      final isLastStep = controlsDetails.onStepContinue == null;
                      return Padding(
                        padding: EdgeInsets.only(top: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_currentStep != 2)
                              ElevatedButton(
                                onPressed: controlsDetails.onStepContinue,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kBiru,
                                ),
                                child: Text(
                                  'Next',
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                            0.032,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            if (_currentStep == 2)
                              ElevatedButton(
                                onPressed: () {
                                  if (areInputsValid()) {
                                    registrasiUser().then((value) {
                                      showSnackbar(
                                          context,
                                          'Success!',
                                          'Akun berhasil dibuat!',
                                          Colors.blue,
                                          const Icon(
                                            LucideIcons.checkCircle2,
                                            size: 26.0,
                                            color: kBiru,
                                          ), 
                                        );
                                      Future.delayed(Duration(seconds: 3), () {
                                        Navigator.pop(context);
                                      });
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kBiru,
                                ),
                                child: Text(
                                  'Submit',
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                            0.032,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            SizedBox(width: 8.0),
                            TextButton(
                              onPressed: controlsDetails.onStepCancel,
                              child: Text(
                                'Back',
                                style: GoogleFonts.poppins(
                                  fontSize:
                                      MediaQuery.of(context).size.width * 0.032,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // OR

                Container(
                  margin: EdgeInsets.only(top: 25, left: 37, right: 37),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: Colors.black,
                          thickness: 2,
                        ),
                      ),
                      Text(
                        ' OR ',
                        style: GoogleFonts.poppins(
                          letterSpacing: 2.0,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const Expanded(
                        child: Divider(
                          color: Colors.black,
                          thickness: 2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Sign in

                Container(
                  margin: EdgeInsets.only(top: 25, left: 37, right: 37),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Sudah memiliki akun ?",
                        style: GoogleFonts.poppins(
                          fontSize: MediaQuery.of(context).size.width * 0.032,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const Padding(padding: EdgeInsets.only(left: 5)),
                      GestureDetector(
                        child: Text(
                          "Sign In",
                          style: GoogleFonts.poppins(
                            fontSize: MediaQuery.of(context).size.width * 0.032,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (m) => const LoginScreen()),
                          );
                        },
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
  }
}
