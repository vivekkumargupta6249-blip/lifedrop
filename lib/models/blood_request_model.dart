class BloodRequestModel {


  final String id;

  final String patientName;

  final String bloodGroup;

  final String hospital;

  final String phone;

  final String status;



  BloodRequestModel({

    required this.id,

    required this.patientName,

    required this.bloodGroup,

    required this.hospital,

    required this.phone,

    required this.status,

  });




  factory BloodRequestModel.fromMap(

      String id,

      Map<String,dynamic> data

      ){


    return BloodRequestModel(

      id:id,

      patientName:data["patientName"] ?? "",

      bloodGroup:data["bloodGroup"] ?? "",

      hospital:data["hospital"] ?? "",

      phone:data["phone"] ?? "",

      status:data["status"] ?? "pending",

    );


  }



}