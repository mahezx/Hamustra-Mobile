import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamustra_mobile/auth/login_screen.dart';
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
import 'package:flutter/services.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with WidgetsBindingObserver, SnackbarHelper {
  late Future<User> userFuture;

  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    userFuture = fetchUser();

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

  Future<void> logoutApi() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString('token');
    var response = await http.post(
      Uri.parse(apiUrl + '/logout-api'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      preferences.remove('token');
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    } else {
      showSnackbar(
        context,
        'Error!',
        'Tidak bisa logout!',
        Colors.red,
        const Icon(
          LucideIcons.xCircle,
          size: 26.0,
          color: kTextBlocker,
        ),
      );
    }
  }

  Future<void> onRefresh() async {
    setState(() {
      userFuture = fetchUser();
    });
  }

  Future<User> fetchUser() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    final response = await http.get(
      Uri.parse(apiUrl + '/get-profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData.containsKey('data')) {
        final dynamic userData = responseData['data']; // Single user data
        final User user = User(
          id: userData['id'],
          userId: userData['user_id'],
          role: userData['role'],
          email: userData['email'],
          password: userData['password'],
          username: userData['username'],
          namaLengkap: userData['nama_lengkap'],
          alamat: userData['alamat'],
          noTelepon: userData['no_telepon'],
          tanggalLahir: userData['tanggal_lahir'],
          jenisKelamin: userData['jenis_kelamin'],
          isActive: userData['is_active'],
          avatar: userData['avatar'],
          isEnable: userData['is_enable'],
        );

        return user; // Return the single user object
      } else {
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load user data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                child: FutureBuilder<User?>(
                  future: fetchUser(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      // While waiting for the data to load
                      return ListView(
                        scrollDirection: Axis.vertical,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: [
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.28,
                                    height: MediaQuery.of(context).size.width *
                                        0.28,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(90),
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Container(
                                    width: 150,
                                    height: 20,
                                    color: Colors.white,
                                  ),
                                  SizedBox(height: 6),
                                  Container(
                                    width: 100,
                                    height: 20,
                                    color: Colors.white,
                                  ),
                                  SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, left: 10),
                                    child: Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 20),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 20,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, left: 10),
                                    child: Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 20),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 20,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, left: 10),
                                    child: Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 20),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 20,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, left: 10),
                                    child: Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 20),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 20,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, left: 10),
                                    child: Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 20),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 20,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 20),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 20,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          // Repeat the same pattern for other widgets
                        ],
                      );
                      } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    } else if (snapshot.hasData) {
                      final user = snapshot.data!;
                      return ListView(
                        scrollDirection: Axis.vertical,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: [
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(90),
                                  child: user.avatar != 'null'
                                      ? Image.network(
                                          '$storageUrl${user.avatar}',
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.28,
                                          fit: BoxFit.fill,
                                          errorBuilder: (BuildContext context,
                                              Object exception,
                                              StackTrace? stackTrace) {
                                            return Image.asset(
                                                'assets/img/default.png',
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.28,
                                                fit: BoxFit.cover);
                                          },
                                        )
                                      : Image.asset('assets/img/default.png',
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.033,
                                          fit: BoxFit.cover),
                                ),
                                SizedBox(height: 20),
                                Text(user.namaLengkap ?? '',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color: kTextAbu,
                                      fontWeight: FontWeight.w600,
                                    )),
                                SizedBox(height: 6),
                                Text(user.role!.toUpperCase() ?? '',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: kTextAbu,
                                      fontWeight: FontWeight.w500,
                                    )),
                                SizedBox(height: 10),
                              ],
                            ),
                          ),
                          // nama depan
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 10, left: 10),
                                  child: Text('Nama Lengkap',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: kTextAbu,
                                        fontWeight: FontWeight.w400,
                                      )),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 20),
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20)),
                                    color: kButtonAbu,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(user.namaLengkap ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            color:kTextAbu,
                                            fontWeight: FontWeight.w500,
                                          )),
                                          const Spacer(),
                                      const Icon(
                                        LucideIcons.userCircle,
                                        color: kBorder,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // nama belakang
                          Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 10, left: 10),
                                  child: Text('Username',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: kTextAbu,
                                        fontWeight: FontWeight.w400,
                                      )),
                                      
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 20),
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20)),
                                    color: kButtonAbu,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(user.username ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            color:kTextAbu,
                                            fontWeight: FontWeight.w500,
                                          )),
                                          const Spacer(),
                                      const Icon(
                                        LucideIcons.user,
                                        color: kBorder,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // divisi
                          Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 10, left: 10),
                                  child: Text('Alamat Email',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: kTextAbu,
                                        fontWeight: FontWeight.w400,
                                      )),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 20),
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20)),
                                    color: kButtonAbu,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(user.email ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            color:kTextAbu,
                                            fontWeight: FontWeight.w500,
                                          )),
                                      const Spacer(),
                                      const Icon(
                                        LucideIcons.mail,
                                        color: kBorder,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // divisi
                          Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 10, left: 10),
                                  child: Text('Jenis Kelamin',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: kTextAbu,
                                        fontWeight: FontWeight.w400,
                                      )),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 20),
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20)),
                                    color: kButtonAbu,
                                  ),
                                  child: Row(
                                    children: [
                                      Text((() {
                                        if (user.jenisKelamin == 'laki-laki') {
                                          return 'Laki-laki';
                                        } else if (user.jenisKelamin ==
                                            'perempuan') {
                                          return 'Perempuan';
                                        } else {
                                          return 'Unknown';
                                        }
                                      })(),
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            color:kTextAbu,
                                            fontWeight: FontWeight.w500,
                                          )),
                                      const Spacer(),
                                      const Icon(
                                        LucideIcons.personStanding,
                                        color: kBorder,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 10, left: 10),
                                  child: Text('Nomor Telepon',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: kTextAbu,
                                        fontWeight: FontWeight.w400,
                                      )),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 20),
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20)),
                                    color: kButtonAbu,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(user.noTelepon ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            color:kTextAbu,
                                            fontWeight: FontWeight.w500,
                                          )),
                                      const Spacer(),
                                      const Icon(
                                        LucideIcons.phone,
                                        color: kBorder,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            height: 50,
                            margin: EdgeInsets.only(top: 30),
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {
                                logoutApi();
                              },
                              style: TextButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      side: BorderSide(color: Colors.red))),
                              child: Text(
                                "Log Out",
                                style: GoogleFonts.getFont('Poppins',
                                    textStyle: TextStyle(
                                        fontSize:
                                            MediaQuery.of(context).size.width *
                                                0.039,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red)),
                              ),
                            ),
                          ),
                          // staff id
                        ],
                      );
                    } else {
                      // If no data is available
                      return Text('No user data available');
                    }
                  },
                ),
              ),
            ],
          )),
    );
  }
}
