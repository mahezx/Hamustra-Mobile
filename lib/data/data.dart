import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

const Color kText = Color(0xFF000000);
const Color kIcon = Color(0xFF141414);
const Color kBorder = Color.fromRGBO(182, 182, 182, 1);
const Color kInput = Color(0xFFF4F4F4);
const Color kBiru = Color(0xFF0084FF);
const Color kPutih = Color(0xFFFFFFFF);
const Color kTextBlocker = Color.fromARGB(255, 202, 67, 67);
const Color kTextAbu = Color.fromARGB(255, 114, 114, 114);
const Color kTextSubAbu = Color(0xffBDBDBD);
const Color kButtonAbu = Color(0xffF7F7F7);
const Color kGaris = Color(0xff6B6B6B);

List<IconData> listOfIcons = [
  LucideIcons.home,
  LucideIcons.search,
  LucideIcons.bookMarked,
  LucideIcons.history,
  LucideIcons.user,
];

mixin SnackbarHelper<T extends StatefulWidget> on State<T> {
  late Timer _timer;
  bool _isSnackbarVisible = false;

  void showDynamicSnackbar(
  BuildContext context,
  String message,
  String submessage,
  Color backgroundColor,
  Icon customIcon,
) {
  final overlay = Overlay.of(context)!;
  OverlayEntry overlayEntry;

  overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).size.height * 0.03,
      width: MediaQuery.of(context).size.width,
      child: Material(
        color: Colors.transparent,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Container(
              padding: const EdgeInsets.all(4.0),
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [customIcon],
                        ),
                        const SizedBox(
                          width: 15,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.65,
                              child: Text(
                                message,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                softWrap: true,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 0.5),
                            ),
                            Text(
                              submessage,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
                                fontSize: 10,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Overlay.of(context)?.insert(overlayEntry);

  // Hide the snackbar after 3 seconds
  Future.delayed(const Duration(seconds: 3), () {
    overlayEntry.remove();
  });
}

}
