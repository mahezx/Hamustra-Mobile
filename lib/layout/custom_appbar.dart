import 'package:flutter/material.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';

class CustomAppbar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppbar({super.key});

  @override
  State<CustomAppbar> createState() => _CustomAppbarState();
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _CustomAppbarState extends State<CustomAppbar> {
  late SharedPreferences _sharedPreferences;
  String? _name;
  String? _role;
  String? _avatar;

  @override
  void initState() {
    super.initState();
    _loadUserData();

  }
  

  _loadUserData() async {
    _sharedPreferences = await SharedPreferences.getInstance();
    setState(() {
      _name = _sharedPreferences.getString('nama_lengkap') ?? 'Guest';
      _role = _sharedPreferences.getString('role') ?? 'Guest';
      _avatar = _sharedPreferences.getString('avatar') ?? 'default';
    });
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    String formattedDateTime = DateFormat('yyyy-MM-dd').format(now);
    if (_name == null || _role == null || _avatar == null) {
      return AppBar(
        surfaceTintColor: Colors.transparent,
        elevation: 0.1,
        title: Row(
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: CircleAvatar(
                radius: MediaQuery.of(context).size.width * 0.04,
                backgroundColor: Colors.grey[300],
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.028,
            ),
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.grey[300],
                    width: 80,
                    height: 14,
                  ),
                  const SizedBox(height: 5),
                  Container(
                    color: Colors.grey[300],
                    width: 60,
                    height: 10,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Align(
              alignment: Alignment.center,
              child: Icon(
                Icons.notifications_none_sharp,
                color: Color.fromRGBO(67, 129, 202, 1),
              ),
            ),
          ),
          SizedBox(width: 10),
        ],
      );
    } else {
      return AppBar(
        elevation: 0.1,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(90),
              child: Image.network(
                      storageUrl + _avatar!,
                      height: MediaQuery.of(context).size.height * 0.033,
                      fit: BoxFit.cover,
                      errorBuilder: (BuildContext context, Object exception,
                          StackTrace? stackTrace) {
                        return Image.asset('assets/img/default.png',
                            height: MediaQuery.of(context).size.height * 0.033,
                            fit: BoxFit.cover);
                      },
                    )
                 
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.028,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ' + _name!,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _role!.toUpperCase() + ' | ' + formattedDateTime,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.black45,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        // actions: [
        //   Align(
        //       alignment: Alignment.center,
        //       child: IconButton(
        //         onPressed: () {
         
        //         },
        //         icon: Icon(
        //           Icons.notifications_none_sharp,
        //           color: Color.fromRGBO(67, 129, 202, 1),
        //         ),
        //       )),
        //   SizedBox(width: 10),
        // ],
      );
    }
  }
}
