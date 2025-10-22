import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:hadhirapps/user.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

class Profilescreen extends StatefulWidget {
  const Profilescreen({super.key});

  @override
  State<Profilescreen> createState() => _ProfilescreenState();
}

class _ProfilescreenState extends State<Profilescreen> {
  double screenHeight = 0;
  double screenWidth = 0;

  Color primary = Color(0xFF5F7E78);
  String birth = 'Date of Birth';

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  Future<void> pickUploadProfilePic() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxHeight: 512,
      maxWidth: 512,
      imageQuality: 90,
    );

    Reference ref = FirebaseStorage.instance.ref().child(
      "profile_pics/${User.employeeId.toLowerCase()}_profilepic.jpg",
    );

    await ref.putFile(File(image!.path));

    ref.getDownloadURL().then((value) {
      setState(() async {
        User.profilePicLink = value;

        await FirebaseFirestore.instance
            .collection("Employee")
            .doc(User.id)
            .update({'profilePic': value});
      });
    });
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
            GestureDetector(
              onTap: () {
                pickUploadProfilePic();
              },
              child: Container(
                alignment: Alignment.center,
                margin: EdgeInsets.only(top: 80, bottom: 24),
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: primary,
                ),
                child: Center(
                  child: User.profilePicLink == " "
                      ? Icon(Icons.person, color: Colors.white, size: 80)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(User.profilePicLink),
                        ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Text(
                'Employee ${User.employeeId}',
                style: TextStyle(fontFamily: "NexaHeavyBold", fontSize: 18),
              ),
            ),
            const SizedBox(height: 24),
            User.canEdit ? textField('First Name', 'First Name', firstNameController) : field('First Name', User.firstName),
            User.canEdit?textField('Last Name', 'Last Name', lastNameController) : field('Last Name', User.lastName),
            User.canEdit ? GestureDetector(
              onTap: () {
                showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1945),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.light(
                          primary: primary,
                          secondary: primary,
                          onSecondary: Colors.white,
                        ),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(foregroundColor: primary),
                        ),
                        textTheme: const TextTheme(
                          headlineMedium: TextStyle(
                            fontFamily: "NexaHeavyBold",
                          ),
                          labelSmall: TextStyle(fontFamily: "NexaHeavyBold"),
                          labelLarge: TextStyle(fontFamily: "NexaHeavyBold"),
                        ),
                      ),
                      child: child!,
                    );
                  },
                ).then((value) {
                  setState(() {
                    birth = DateFormat('MM/dd/yyyy').format(value!);
                  });
                });
              },
              child: field('Date of Birth', birth)
            ) : field('Date of Birth', User.birthDate),
            User.canEdit ? textField('Address', 'Address',addressController): field('Address', User.address),
            User.canEdit
                ? GestureDetector(
                    onTap: () async {
                      String firstName = firstNameController.text;
                      String lastName = lastNameController.text;
                      String birthDate = birth;
                      String address = addressController.text;

                      if (User.canEdit) {
                        if (firstName.isEmpty) {
                          showSnackbar('Please enter your first name');
                        } else if (lastName.isEmpty) {
                          showSnackbar('please enter your last name');
                        } else if (birthDate.isEmpty) {
                          showSnackbar('Please enter your birth date');
                        } else if (address.isEmpty) {
                          showSnackbar('Please enter your address');
                        } else {
                          await FirebaseFirestore.instance
                              .collection("Employee")
                              .doc(User.id)
                              .update({
                                'firstName': firstName,
                                'lastName': lastName,
                                'birthDate': birthDate,
                                'address': address,
                                'canEdit': false,
                              })
                              .then((value) {
                                setState(() {
                                  User.canEdit = false;
                                  User.firstName = firstName;
                                  User.lastName = lastName;
                                  User.birthDate = birthDate;
                                  User.address = address;
                                });
                              });
                        }
                      } else {
                        showSnackbar(
                          'you can\'t edit anymore, please contact support team',
                        );
                      }
                    },
                    child: Container(
                      height: kToolbarHeight,
                      width: screenWidth,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: primary,
                      ),
                      child: Center(
                        child: Text(
                          'SAVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'NexaHeavyBold',
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
          ],
        ),
      ),
    );
  }

  Widget field(String title ,String text) {
    return Column(
      children: [
        Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'NexaHeavyBold',
                  color: Colors.black87,
                ),
              ),
            ),
        Container(
          height: kToolbarHeight,
          width: screenWidth,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.only(left: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.black54),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              style: TextStyle(
                color: Colors.black54,
                fontFamily: 'NexaHeavyBold',
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void showSnackbar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
    );
  }
}

Widget textField(String title, String hint, TextEditingController controller) {
  return Column(
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'NexaHeavyBold',
            color: Colors.black87,
          ),
        ),
      ),
      Container(
        margin: EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          cursorColor: Colors.black54,
          maxLines: 1,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.black54,
              fontFamily: 'NexaHeavyBold',
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.black54),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.black54),
            ),
          ),
        ),
      ),
    ],
  );
}
