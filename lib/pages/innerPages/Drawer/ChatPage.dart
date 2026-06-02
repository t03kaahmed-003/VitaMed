import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:finalproject/consts.dart';

class PharmacyChatScreen extends StatefulWidget {
  final String token;
  final String pharmacyName;

  const PharmacyChatScreen({
    Key? key,
    required this.token,
    required this.pharmacyName,
  }) : super(key: key);

  @override
  _PharmacyChatScreenState createState() => _PharmacyChatScreenState();
}
class _PharmacyChatScreenState extends State<PharmacyChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<dynamic> _messages = [];
  List<int> _selectedMessages = []; // لحفظ الرسائل المحددة
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _fetchMessages() async {
    try {
      final response = await http.get(
        Uri.parse('https://pharmauthentication.runasp.net/api/Messages/${widget.pharmacyName}'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _messages = jsonDecode(response.body);
          _isLoading = false;
        });
        _scrollToBottom();
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }




  // تغيير خاصية الرسائل المحددة
  void _toggleMessageSelection(int index) {
    setState(() {
      if (_selectedMessages.contains(index)) {
        _selectedMessages.remove(index);  // إزالة من المحددة
      } else {
        _selectedMessages.add(index);  // إضافة للتحديد
      }
    });
  }

  // حذف الرسائل المحددة
  Future<void> _deleteSelectedMessages() async {
    final selectedMessageIds = _selectedMessages.map((index) => _messages[index]['id']).toList();

    try {
      final response = await http.delete(
        Uri.parse('https://pharmauthentication.runasp.net/api/Messages/${widget.pharmacyName}/delete'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'messageIds': selectedMessageIds,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          // حذف الرسائل من الواجهة بعد النجاح
          _messages.removeWhere((message) => selectedMessageIds.contains(message['id']));
          _selectedMessages.clear();  // مسح الرسائل المحددة
        });
      }
    } catch (e) {
      // إدارة الخطأ
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.pharmacyName,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          if (_selectedMessages.isNotEmpty) // إظهار الزر فقط عندما يتم تحديد رسائل
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: _deleteSelectedMessages,  // حذف الرسائل المحددة
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Text(
                          'No messages yet',
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.all(8),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          return _buildMessageBubble(index, _messages[index]);
                        },
                      ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(int index, Map<String, dynamic> message) {
    final isMe = message['sentBy'] == 1; // Adjust based on your API
    final timestamp = DateTime.parse(message['timestamp']);
    final formattedTime = DateFormat('hh:mm a').format(timestamp);

    return GestureDetector(
      onTap: () => _toggleMessageSelection(index), // التحديد عند الضغط
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isMe ? AppColors.primary : Color(0xFFF1F1F1),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: isMe ? Radius.circular(12) : Radius.circular(0),
                    bottomRight: isMe ? Radius.circular(0) : Radius.circular(12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message['messageText'],
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      formattedTime,
                      style: TextStyle(
                        color: isMe ? Colors.white70 : Colors.grey[600],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.attach_file, color: AppColors.primary),
                    onPressed: () {
                      // Implement attachment functionality if needed
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  // إرسال الرسالة
  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final messageText = _messageController.text;
    _messageController.clear();

    // Add the message to UI immediately
    setState(() {
      _messages.add({
        'messageText': messageText,
        'sentBy': 1, // Assuming 1 is the user
        'timestamp': DateTime.now().toIso8601String(),
        'isRead': false,
      });
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse('https://pharmauthentication.runasp.net/api/Messages/${widget.pharmacyName}'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'MessageText': messageText,
        }),
      );

      if (response.statusCode != 200) {
        // Handle error if needed
      }
    } catch (e) {
      // Handle error silently
    }
  }
}
