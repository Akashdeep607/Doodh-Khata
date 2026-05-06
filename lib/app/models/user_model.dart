class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String photoURL;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoURL,
  });

  factory UserModel.fromFirebaseUser(dynamic user) {
    return UserModel(
      uid: user.uid as String,
      email: user.email as String? ?? '',
      displayName: user.displayName as String? ?? '',
      photoURL: user.photoURL as String? ?? '',
    );
  }
}
