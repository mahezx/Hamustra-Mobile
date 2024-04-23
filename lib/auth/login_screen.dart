import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamustra_mobile/auth/register_screen.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:hamustra_mobile/layout/main_layout.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucide_icons/lucide_icons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with WidgetsBindingObserver, SnackbarHelper {
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  void showSnackbar(BuildContext context, String title, String message, Color color, Icon icon) {
    showDynamicSnackbar(context, title, message, color, icon);
  }


  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  void loginUser() async {
    final data = {
      'username': username.text.toString(),
      'password': password.text.toString(),
    };
    final result = await API().postRequest(route: '/login-api', data: data);

    print(result.body);
    final response = jsonDecode(result.body);
    if (response['status'] == 200) {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      await preferences.setInt('id', response['user']['id']);
      await preferences.setString('avatar', response['user']['avatar'] ?? 'default');
      await preferences.setString('role', response['user']['role']);
      await preferences.setString('username', response['user']['username']);
      await preferences.setString('email', response['user']['email']);
      await preferences.setString('password', response['user']['password']);
      await preferences.setString('nama_lengkap', response['user']['nama_lengkap']);
      await preferences.setInt('is_enable', response['user']['is_enable']);
      await preferences.setString('email', response['user']['email']);
      await preferences.setString('token', response['token']);

      // ignore: unused_local_variable
      showSnackbar(
      context,
      'Success!',
      response['message'],
      Colors.blue,
      const Icon(
        LucideIcons.checkCircle2,
        size: 26.0,
        color: kBiru,
      ), 
    );

    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => MainLayout(),
    ));
  } else if(response['status'] == 500) {
    showSnackbar(
      context,
      'Error!',
      response['message'],
      Colors.red,
      const Icon(
        LucideIcons.xCircle,
        size: 26.0,
        color: kTextBlocker,
      ), 
    );
  }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width * 1,
        height: MediaQuery.of(context).size.height * 1,
        color: kBiru,
        child: ListView(
          scrollDirection: Axis.vertical,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.42,
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                      image: const DecorationImage(
                        image: AssetImage('assets/img/logo-coin.png'),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: Colors.white, width: 1),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(100))),
                  height: 150,
                  width: 150,
                ),
              ),
            ),
            Container(
              height: MediaQuery.of(context).size.height * 0.58,
              padding: EdgeInsets.symmetric(horizontal: 37),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(50),
                    topRight: Radius.circular(50)),
                color: Colors.white,
              ),
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 20),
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
                                  color: kText),
                            )
                          ],
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Column(
                          children: [
                            Text(
                              'Tolong masukkan akun anda untuk mengakses aplikasi ini!',
                              style: GoogleFonts.poppins(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.w500,
                                color: kText,
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  TextFormField(
                    controller: username,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),
                    decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          borderSide:
                              BorderSide(width: 1, color: Colors.black),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          borderSide:
                              BorderSide(width: 1, color: Colors.black),
                        ),
                        labelText: 'Username',
                        labelStyle:GoogleFonts.poppins(
                      fontSize: 14,
                      color: kText,
                    ),),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  TextFormField(
                    controller: password,
                    obscureText: _obscureText,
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
                      suffixIcon: IconButton(
                        icon: Icon(
                          // Based on passwordVisible state choose the icon
                          _obscureText
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      ),
                    ),
                  ),

                  // BUTTON

                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(top: 15),
                    child: Column(
                      children: [
                        TextButton(
                          child: Text(
                            'LOGIN',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: kBiru,
                            fixedSize: const Size(double.maxFinite, 45),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(
                                  10)), // Set border radius to zero
                            ),
                          ),
                          onPressed: () {
                            FocusScope.of(context).requestFocus(FocusNode());

                            loginUser();
                          },
                        ),
                      ],
                    ),
                  ),

                  // OR

                  Container(
                    margin: EdgeInsets.only(top: 25),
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
                        )
                      ],
                    ),
                  ),

                  // // GOOGLE

                  // Container(
                  //   alignment: Alignment.center,
                  //   margin: EdgeInsets.only(top: 20),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.center,
                  //     children: [
                  //       GestureDetector(
                  //         onTap: () {},
                  //         child: Container(
                  //           child: SvgPicture.asset(
                  //             'assets/svg/google-svgrepo-com.svg',
                  //             height: 30,
                  //             width: 30,
                  //             fit: BoxFit.scaleDown,
                  //           ),
                  //           height: 40,
                  //           width: 40,
                  //           decoration: BoxDecoration(
                  //             color: Colors.transparent,
                  //             border: Border.all(color: Colors.black),
                  //             borderRadius: BorderRadius.circular(80),
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  //Sign UP
                  Container(
                    margin: EdgeInsets.only(top: 25),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Belum memiliki akun ?",
                          style: GoogleFonts.poppins(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.032,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                        const Padding(padding: EdgeInsets.only(left: 5)),
                        GestureDetector(
                          child: Text(
                            "Sign Up",
                            style: GoogleFonts.poppins(
                                fontSize:
                                    MediaQuery.of(context).size.width * 0.032,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent),
                          ),
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (m) => const RegisterScreen()));
                          },
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
