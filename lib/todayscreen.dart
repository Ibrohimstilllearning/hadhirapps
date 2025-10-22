import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hadhirapps/user.dart';
import 'package:intl/intl.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'dart:async';

class Todayscreen extends StatefulWidget {
  const Todayscreen({super.key});

  @override
  State<Todayscreen> createState() => _TodayscreenState();
}

class _TodayscreenState extends State<Todayscreen> {
  double screenHeight = 0;
  double screenWidth = 0;

  String checkIn = "--/--";
  String checkOut = "--/--";
  String location = " ";

  Color primary = Color(0xFF5F7E78);

  @override
  void initState() {
    super.initState();
    _getRecord();
  }

  void _getLocation() async {
    List<Placemark> placemark = await placemarkFromCoordinates(
      User.lat,
      User.long,
    );

    setState(() {
      location =
          "${placemark[0].street}, ${placemark[0].administrativeArea}, ${placemark[0].postalCode}, ${placemark[0].country}";
    });
  }

  void _getRecord() async {
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection("Employee")
          .where('id', isEqualTo: User.employeeId)
          .get();
      print(snap.docs[0].id);

      DocumentSnapshot snap2 = await FirebaseFirestore.instance
          .collection("Employee")
          .doc(snap.docs[0].id)
          .collection("Record")
          .doc(DateFormat('dd MMM yyyy').format(DateTime.now()))
          .get();
      setState(() {
        checkIn = snap2['checkIn'];
        checkOut = snap2['checkOut'];
      });
    } catch (e) {
      setState(() {
        checkIn = "--/--";
        checkOut = "--/--";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    screenHeight = MediaQuery.of(context).size.height;
    screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              alignment: Alignment.centerLeft,
              margin: const EdgeInsets.only(top: 32),
              child: Text(
                "Welcome",
                style: TextStyle(
                  color: Colors.black54,
                  fontFamily: 'NexaExtraLight',
                  fontSize: screenWidth / 20,
                ),
              ),
            ),
            Container(
              alignment: Alignment.centerLeft,
              child: Text(
                "Employee " + User.employeeId,
                style: TextStyle(
                  color: Colors.black54,
                  fontFamily: 'NexaHeavyBold',
                  fontSize: screenWidth / 18,
                ),
              ),
            ),
            Container(
              alignment: Alignment.centerLeft,
              margin: EdgeInsets.only(top: 32),
              child: Text(
                "Today's status",
                style: TextStyle(
                  color: Colors.black54,
                  fontFamily: 'NexaHeavyBold',
                  fontSize: screenWidth / 20,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 12, bottom: 32),
              height: 150,
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(2, 2),
                  ),
                ],
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Check In",
                          style: TextStyle(
                            fontFamily: "NexaExtraLight",
                            fontSize: screenWidth / 20,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          checkIn,
                          style: TextStyle(
                            fontFamily: "NexaHeavyBold",
                            fontSize: screenWidth / 18,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Check Out",
                          style: TextStyle(
                            fontFamily: "NexaExtraLight",
                            fontSize: screenWidth / 20,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          checkOut,
                          style: TextStyle(
                            fontFamily: "NexaHeavyBold",
                            fontSize: screenWidth / 18,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              alignment: Alignment.centerLeft,
              child: RichText(
                text: TextSpan(
                  text: DateTime.now().day.toString(),
                  style: TextStyle(
                    color: primary,
                    fontSize: screenWidth / 18,
                    fontFamily: 'NexaHeavyBold',
                  ),
                  children: [
                    TextSpan(
                      text: DateFormat(' MMM yyyy').format(DateTime.now()),
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: screenWidth / 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            StreamBuilder(
              stream: Stream.periodic(const Duration(seconds: 1)),
              builder: (context, asyncSnapshot) {
                return Container(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    DateFormat('hh:mm:ss a').format(DateTime.now()),
                    style: TextStyle(
                      fontFamily: "NexaExtraLight",
                      fontSize: screenWidth / 20,
                      color: Colors.black54,
                    ),
                  ),
                );
              },
            ),
            checkOut == "--/--"
                ? Container(
                    margin: EdgeInsets.only(top: 24, bottom: 12),
                    child: Builder(
                      builder: (context) {
                        final GlobalKey<SlideActionState> key = GlobalKey();

                        return SlideAction(
                          text: checkIn == "--/--"
                              ? "Slide To Check In"
                              : "Slide to Check out",
                          textStyle: TextStyle(
                            color: Colors.black54,
                            fontFamily: "NexaExtraLight",
                            fontSize: screenWidth / 20,
                          ),
                          outerColor: Colors.white,
                          innerColor: primary,
                          key: key,
                          onSubmit: () async {
                            if (User.lat != 0) {
                              _getLocation();

                              QuerySnapshot snap = await FirebaseFirestore
                                  .instance
                                  .collection("Employee")
                                  .where('id', isEqualTo: User.employeeId)
                                  .get();
                              print(snap.docs[0].id);

                              DocumentSnapshot snap2 = await FirebaseFirestore
                                  .instance
                                  .collection("Employee")
                                  .doc(snap.docs[0].id)
                                  .collection("Record")
                                  .doc(
                                    DateFormat(
                                      'dd MMM yyyy',
                                    ).format(DateTime.now()),
                                  )
                                  .get();

                              try {
                                String checkIn = snap2['checkIn'];

                                setState(() {
                                  checkOut = DateFormat(
                                    'hh:mm',
                                  ).format(DateTime.now());
                                });

                                await FirebaseFirestore.instance
                                    .collection("Employee")
                                    .doc(snap.docs[0].id)
                                    .collection("Record")
                                    .doc(
                                      DateFormat(
                                        'dd MMM yyyy',
                                      ).format(DateTime.now()),
                                    )
                                    .update({
                                      'date': Timestamp.now(),
                                      'checkIn': checkIn,
                                      'checkOut': DateFormat(
                                        'hh:mm',
                                      ).format(DateTime.now()),
                                      'checkInlocation': location,
                                    });
                              } catch (e) {
                                setState(() {
                                  checkIn = DateFormat(
                                    'hh:mm',
                                  ).format(DateTime.now());
                                });
                                await FirebaseFirestore.instance
                                    .collection("Employee")
                                    .doc(snap.docs[0].id)
                                    .collection("Record")
                                    .doc(
                                      DateFormat(
                                        'dd MMM yyyy',
                                      ).format(DateTime.now()),
                                    )
                                    .set({
                                      'date': Timestamp.now(),
                                      'checkIn': DateFormat(
                                        'hh:mm',
                                      ).format(DateTime.now()),
                                      'checkOut': '--/--',
                                      'checkOutlocation': location,
                                    });
                              }
                              key.currentState!.reset();
                            } else {
                              Timer(Duration(seconds: 3), () async {
                                _getLocation();

                                QuerySnapshot snap = await FirebaseFirestore
                                    .instance
                                    .collection("Employee")
                                    .where('id', isEqualTo: User.employeeId)
                                    .get();
                                print(snap.docs[0].id);

                                DocumentSnapshot snap2 = await FirebaseFirestore
                                    .instance
                                    .collection("Employee")
                                    .doc(snap.docs[0].id)
                                    .collection("Record")
                                    .doc(
                                      DateFormat(
                                        'dd MMM yyyy',
                                      ).format(DateTime.now()),
                                    )
                                    .get();

                                try {
                                  String checkIn = snap2['checkIn'];

                                  setState(() {
                                    checkOut = DateFormat(
                                      'hh:mm',
                                    ).format(DateTime.now());
                                  });

                                  await FirebaseFirestore.instance
                                      .collection("Employee")
                                      .doc(snap.docs[0].id)
                                      .collection("Record")
                                      .doc(
                                        DateFormat(
                                          'dd MMM yyyy',
                                        ).format(DateTime.now()),
                                      )
                                      .update({
                                        'date': Timestamp.now(),
                                        'checkIn': checkIn,
                                        'checkOut': DateFormat(
                                          'hh:mm',
                                        ).format(DateTime.now()),
                                        'checkInlocation': location,
                                      });
                                } catch (e) {
                                  setState(() {
                                    checkIn = DateFormat(
                                      'hh:mm',
                                    ).format(DateTime.now());
                                  });
                                  await FirebaseFirestore.instance
                                      .collection("Employee")
                                      .doc(snap.docs[0].id)
                                      .collection("Record")
                                      .doc(
                                        DateFormat(
                                          'dd MMM yyyy',
                                        ).format(DateTime.now()),
                                      )
                                      .set({
                                        'date': Timestamp.now(),
                                        'checkIn': DateFormat(
                                          'hh:mm',
                                        ).format(DateTime.now()),
                                        'checkOut': '--/--',
                                        'checkOutlocation': location,
                                      });
                                }
                                key.currentState!.reset();
                              });
                            }
                          },
                        );
                      },
                    ),
                  )
                : Container(
                    margin: EdgeInsets.only(top: 32, bottom: 32),
                    child: Text(
                      "You've checked out Today",
                      style: TextStyle(
                        fontFamily: "NexaExtraLight",
                        fontSize: screenWidth / 20,
                        color: Colors.black54,
                      ),
                    ),
                  ),
            location != " " ? Text('Location: ' + location) : const SizedBox(),
          ],
        ),
      ),
    );
  }
}
