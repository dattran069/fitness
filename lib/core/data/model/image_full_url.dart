class ImageFullUrl {
  String? key;
  String? path;
  int? status;
  String? storage;
  ImageFullUrl({this.key, this.path, this.status,this.storage});

  ImageFullUrl.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    path = json['path'];
    status = json['status'];
    storage = json['storage'];
    if(status != 200){
      path = '';
    }
  }

  @override
  String toString() {
    return 'ImageFullUrl{key: $key, path: $path, status: $status storage: $storage}';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['path'] = path;
    data['status'] = status;
    data['storage'] = storage;
    return data;
  }
}
class VideoFullUrl {
  String? key;
  String? path;
  int? status;

  VideoFullUrl({this.key, this.path, this.status});

  VideoFullUrl.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    path = json['path'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['path'] = path;
    data['status'] = status;
    return data;
  }
}