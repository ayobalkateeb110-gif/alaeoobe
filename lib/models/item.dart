class Item {
  final String group;
  final String title;
  final double usd;

  const Item(this.group, this.title, this.usd);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          group == other.group &&
          title == other.title &&
          usd == other.usd;

  @override
  int get hashCode => Object.hash(group, title, usd);
}

class RepairOrder {
  final int stage;
  final String? device;
  final String? note;

  const RepairOrder({required this.stage, this.device, this.note});

  factory RepairOrder.fromDynamic(dynamic raw) {
    if (raw is num) {
      return RepairOrder(stage: raw.toInt());
    }
    if (raw is Map<String, dynamic>) {
      return RepairOrder(
        stage: (raw['stage'] as num?)?.toInt() ?? 0,
        device: raw['device']?.toString(),
        note: raw['note']?.toString(),
      );
    }
    return const RepairOrder(stage: 0);
  }

  Map<String, dynamic> toJson() => {
        'stage': stage,
        if (device != null && device!.isNotEmpty) 'device': device,
        if (note != null && note!.isNotEmpty) 'note': note,
      };
}
