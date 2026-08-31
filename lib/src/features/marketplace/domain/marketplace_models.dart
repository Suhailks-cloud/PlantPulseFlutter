import 'package:hive/hive.dart';

part 'marketplace_models.g.dart';

@HiveType(typeId: 3)
class ListingModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String description;
  @HiveField(3)
  final String? imageUrl;
  @HiveField(4)
  final double price;
  @HiveField(5)
  final String location;
  @HiveField(6)
  final String sellerId;
  @HiveField(7)
  final String category;
  @HiveField(8)
  final String status;
  @HiveField(9)
  final String? plantId;
  final String? sellerName;

  ListingModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.price,
    required this.location,
    required this.sellerId,
    required this.category,
    required this.status,
    this.plantId,
    this.sellerName,
  });

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    return ListingModel(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl:
          json['imageUrl'] ?? json['image'] as String?, // Django uses 'image'
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      location: json['location'] as String? ?? '',
      sellerId: json['seller_id']?.toString() ?? '',
      category: json['category'] as String? ?? 'OTHER',
      status: json['status'] as String? ?? 'AVAILABLE',
      plantId: json['plant_id']?.toString() ?? json['plantId']?.toString(),
      sellerName:
          json['seller_name']?.toString() ?? json['sellerName']?.toString(),
    );
  }
}

class ConversationSummaryModel {
  final String id;
  final String listingTitle;
  final String otherPartyName;
  final String lastMessage;
  final DateTime lastUpdated;

  ConversationSummaryModel({
    required this.id,
    required this.listingTitle,
    required this.otherPartyName,
    required this.lastMessage,
    required this.lastUpdated,
  });

  factory ConversationSummaryModel.fromJson(Map<String, dynamic> json) {
    return ConversationSummaryModel(
      id: json['id'].toString(),
      listingTitle: json['listing_title'] as String,
      otherPartyName: json['other_party_name'] as String,
      lastMessage: json['last_message'] as String,
      lastUpdated: DateTime.parse(json['last_updated'] as String),
    );
  }
}

@HiveType(typeId: 4)
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String senderId;
  @HiveField(2)
  final String content;
  @HiveField(3)
  final DateTime timestamp;
  @HiveField(4)
  final bool isMine;
  @HiveField(5)
  final String? conversationId;
  @HiveField(6)
  final String? recipientId;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.isMine,
    this.conversationId,
    this.recipientId,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'].toString(),
      senderId: json['sender_id'].toString(),
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isMine: json['is_mine'] as bool,
      conversationId: json['conversation_id']?.toString() ??
          json['conversationId']?.toString(),
      recipientId:
          json['recipient_id']?.toString() ?? json['recipientId']?.toString(),
    );
  }
}
