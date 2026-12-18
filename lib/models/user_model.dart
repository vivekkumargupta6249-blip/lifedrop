class UserModel {

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String bloodGroup;


  UserModel({

    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.bloodGroup,

  });


  Map<String,dynamic> toMap(){

    return {

      "uid":uid,
      "name":name,
      "email":email,
      "phone":phone,
      "bloodGroup":bloodGroup,
      "createdAt":DateTime.now(),

    };

  }

}