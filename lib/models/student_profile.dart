import 'dart:convert';
import 'dart:typed_data';

class StudentProfile {
  StudentProfile({
    this.name = '',
    this.fieldOfStudy = '',
    this.faculty = '',
    this.studentNumber = '',
    Uint8List? image,
  }) : image = image == null
           ? null
           : Uint8List.fromList(image).asUnmodifiableView();

  final String name;
  final String fieldOfStudy;
  final String faculty;
  final String studentNumber;
  final Uint8List? image;

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
    name: json['name'] as String? ?? '',
    fieldOfStudy: json['fieldOfStudy'] as String? ?? '',
    faculty: json['faculty'] as String? ?? '',
    studentNumber: json['studentNumber'] as String? ?? '',
    image: json['image'] == null ? null : base64Decode(json['image'] as String),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'fieldOfStudy': fieldOfStudy,
    'faculty': faculty,
    'studentNumber': studentNumber,
    'image': image == null ? null : base64Encode(image!),
  };
}
