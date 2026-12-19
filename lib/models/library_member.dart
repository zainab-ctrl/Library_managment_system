class LibraryMember {
  final String id;
  final String name;
  final String email;
  final String studentId;
  final String status;

  const LibraryMember({
    required this.id,
    required this.name,
    required this.email,
    required this.studentId,
    this.status = 'Active',
  });

  factory LibraryMember.fromMap(String id, Map<String, dynamic> data) => LibraryMember(
    id: id,
    name: (data['name'] ?? data['fullName'] ?? '').toString(),
    email: (data['email'] ?? '').toString(),
    studentId: (data['studentId'] ?? data['memberId'] ?? '').toString(),
    status: (data['status'] ?? 'Active').toString(),
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'studentId': studentId,
    'status': status.toLowerCase(),
  };
}
