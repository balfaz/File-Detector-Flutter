class AppSettings {
  String watchFolder;
  String destinationFile;

  AppSettings({required this.watchFolder, required this.destinationFile});

  Map<String, dynamic> toJson() => {
    'watchFolder': watchFolder,
    'destinationFile': destinationFile,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      watchFolder: json['watchFolder'],
      destinationFile: json['destinationFile'],
    );
  }
}
