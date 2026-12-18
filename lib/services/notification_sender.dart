import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationSender {
  NotificationSender._();

  static final NotificationSender instance = NotificationSender._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _queueCollection = 'notification_queue';

  Future<String> sendToUser({
    required String userId,
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic>? data,
  }) async {
    _validateText(title: title, body: body);

    final cleanUserId = userId.trim();

    if (cleanUserId.isEmpty) {
      throw ArgumentError('User ID cannot be empty.');
    }

    final doc = await _firestore.collection(_queueCollection).add({
      'targetType': 'user',
      'userId': cleanUserId,
      'title': title.trim(),
      'body': body.trim(),
      'type': type.trim().isEmpty ? 'general' : type.trim(),
      'data': data ?? <String, dynamic>{},
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'sentAt': null,
      'error': null,
    });

    return doc.id;
  }

  Future<List<String>> sendToUsers({
    required Iterable<String> userIds,
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic>? data,
  }) async {
    _validateText(title: title, body: body);

    final ids = userIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    if (ids.isEmpty) {
      return [];
    }

    final createdIds = <String>[];

    for (var start = 0; start < ids.length; start += 400) {
      final end =
      (start + 400 < ids.length) ? start + 400 : ids.length;

      final chunk = ids.sublist(start, end);

      final batch = _firestore.batch();

      for (final userId in chunk) {
        final ref = _firestore.collection(_queueCollection).doc();

        createdIds.add(ref.id);

        batch.set(ref, {
          'targetType': 'user',
          'userId': userId,
          'title': title.trim(),
          'body': body.trim(),
          'type': type.trim().isEmpty ? 'general' : type.trim(),
          'data': data ?? <String, dynamic>{},
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
          'sentAt': null,
          'error': null,
        });
      }

      await batch.commit();
    }

    return createdIds;
  }

  Future<String> sendToTopic({
    required String topic,
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic>? data,
  }) async {
    _validateText(title: title, body: body);

    final cleanTopic = topic.trim();

    if (cleanTopic.isEmpty) {
      throw ArgumentError('Topic cannot be empty.');
    }

    final doc = await _firestore.collection(_queueCollection).add({
      'targetType': 'topic',
      'topic': cleanTopic,
      'title': title.trim(),
      'body': body.trim(),
      'type': type.trim().isEmpty ? 'general' : type.trim(),
      'data': data ?? <String, dynamic>{},
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'sentAt': null,
      'error': null,
    });

    return doc.id;
  }

  Future<String> sendBloodRequestNotification({
    required String donorUserId,
    required String requestId,
    required String bloodGroup,
    required String hospital,
    String? patientName,
    String? urgency,
  }) {
    return sendToUser(
      userId: donorUserId,
      title: 'Blood Needed: ${bloodGroup.trim()}',
      body: 'A new blood request is available at ${hospital.trim()}.',
      type: 'blood_request',
      data: {
        'requestId': requestId,
        'bloodGroup': bloodGroup.trim(),
        'hospital': hospital.trim(),
        if (patientName != null && patientName.trim().isNotEmpty)
          'patientName': patientName.trim(),
        if (urgency != null && urgency.trim().isNotEmpty)
          'urgency': urgency.trim(),
      },
    );
  }

  Future<String> sendDonorAcceptedNotification({
    required String requesterUserId,
    required String requestId,
    required String donorUserId,
    required String donorName,
  }) {
    return sendToUser(
      userId: requesterUserId,
      title: 'Donor Accepted Your Request',
      body: '${donorName.trim()} has accepted your blood request.',
      type: 'donor_accepted',
      data: {
        'requestId': requestId,
        'donorUserId': donorUserId,
        'donorName': donorName.trim(),
      },
    );
  }

  Future<String> sendRequestStatusNotification({
    required String userId,
    required String requestId,
    required String status,
  }) {
    return sendToUser(
      userId: userId,
      title: 'Blood Request Update',
      body: 'Your blood request status is now ${status.trim()}.',
      type: 'request_status',
      data: {
        'requestId': requestId,
        'status': status.trim(),
      },
    );
  }

  Future<String> sendDonorVerifiedNotification({
    required String donorUserId,
  }) {
    return sendToUser(
      userId: donorUserId,
      title: 'Donor Profile Verified',
      body: 'Your LifeDrop donor profile has been verified.',
      type: 'donor_verified',
    );
  }

  Future<String> sendEmergencyToBloodGroup({
    required String bloodGroup,
    required String requestId,
    required String hospital,
    int? units,
  }) {
    return sendToTopic(
      topic: topicForBloodGroup(bloodGroup),
      title: 'Emergency Blood Request',
      body:
      '${bloodGroup.trim()} blood is urgently needed at ${hospital.trim()}.',
      type: 'emergency_blood_request',
      data: {
        'requestId': requestId,
        'bloodGroup': bloodGroup.trim(),
        'hospital': hospital.trim(),
        if (units != null) 'units': units.toString(),
      },
    );
  }

  static String topicForBloodGroup(String bloodGroup) {
    final value = bloodGroup.trim().toUpperCase();

    const validGroups = {
      'A+',
      'A-',
      'B+',
      'B-',
      'AB+',
      'AB-',
      'O+',
      'O-',
    };

    if (!validGroups.contains(value)) {
      throw ArgumentError(
        'Invalid blood group: $bloodGroup',
      );
    }

    final type =
    value.endsWith('+') ? 'positive' : 'negative';

    final group =
    value.substring(0, value.length - 1);

    return 'donors_${group}_$type';
  }

  void _validateText({
    required String title,
    required String body,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError(
        'Notification title cannot be empty.',
      );
    }

    if (body.trim().isEmpty) {
      throw ArgumentError(
        'Notification body cannot be empty.',
      );
    }

    if (title.trim().length > 120) {
      throw ArgumentError(
        'Notification title is too long.',
      );
    }

    if (body.trim().length > 500) {
      throw ArgumentError(
        'Notification body is too long.',
      );
    }
  }
}