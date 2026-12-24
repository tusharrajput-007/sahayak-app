class LookupItem {
  final String id;
  final String label;

  LookupItem({required this.id, required this.label});

  factory LookupItem.fromJson(Map<String, dynamic> json) {
    return LookupItem(id: json['id'], label: json['label']);
  }
}
