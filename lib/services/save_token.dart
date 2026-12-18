import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';



Future saveFCMToken() async{


  String? token =

  await FirebaseMessaging.instance.getToken();



  if(token != null){


    await FirebaseFirestore.instance

        .collection("users")

        .doc(

        FirebaseAuth.instance.currentUser!.uid

    )

        .update({


      "fcmToken":token,


    });


  }


}