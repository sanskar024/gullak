import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends GetxController
{
 var isLightMode=true.obs;
 var nameuser="".obs;
 var emailuser="".obs;
 var version="".obs;

 @override
 Future<void> onInit() async {
   super.onInit();
  getUserNameAndEmail();
  getAppVersion();
 }




 Future<void> getUserNameAndEmail() async {
   final uid = FirebaseAuth.instance.currentUser?.uid;

   if (uid == null) {
     print('User not logged in');
     return null;
   }

   try {
     DocumentSnapshot userDoc = await FirebaseFirestore.instance
         .collection('users')
         .doc(uid)
         .get();

     if (userDoc.exists) {
       final data = userDoc.data() as Map<String, dynamic>;
       final name = data['name'];
       final email = data['email'];
      nameuser.value=name;
      emailuser.value=email;
     } else {
       print('User document does not exist');
       return null;
     }
   } catch (e) {
     print('Error fetching user data: $e');
     return null;
   }
 }

 void getAppVersion() async {
   final info = await PackageInfo.fromPlatform();

   version.value=info.version;
   version.value+=info.buildNumber;
 }





}