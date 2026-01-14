import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../data/base_url.dart';

class ChatPage extends StatefulWidget {
  final int bookingId;
  final bool isAccepted;

  const ChatPage({
    super.key,
    required this.bookingId,
    required this.isAccepted,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  String? _token;
  int? _myUserId;

  late PusherChannelsFlutter _pusher;

  String get _channelName => 'private-book.${widget.bookingId}';


  Future<void> _loadToken() async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: "Token");
    setState(() {
      _token = token;
    });
  }
  Future<void> _loadMyUserId() async {
    final response = await http.get(
      Uri.parse('${BaseUrl.base_url}api/user/getUserId'),
      headers: {
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        _myUserId = jsonDecode(response.body);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadToken();
    await _loadMyUserId();

    if (widget.isAccepted) {
      await _loadMessages();
      _initPusher();
    }
  }


  Future<void> _loadMessages() async {
    final uri=Uri.parse('${BaseUrl.base_url}api/message/${widget.bookingId}');
    print('TOKEN: $_token');

    final response = await http.get(
      uri,
      headers: {
        "Authorization": "Bearer $_token",
        "Accept": "application/json",
      },
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      setState(() {
        _messages.addAll(
          data.map((e) => {
            'message': e['message'],
            'sender_id': e['sender_id'],
          }),
        );
      });
    }
  }

  Future<void> _initPusher() async {
    _pusher = PusherChannelsFlutter.getInstance();

    await _pusher.init(
      apiKey: 'dd7493f08f59fe6145ac',
      cluster: 'eu',
      useTLS: true,

      onConnectionStateChange: (currentState, previousState) {
        print("PUSHER STATE: $previousState -> $currentState");
      },

      onSubscriptionSucceeded: (channelName, data) {
        print("SUBSCRIBED SUCCESS: $channelName");
      },

      onSubscriptionError: (message, error) {
        print("SUB ERROR: $message | $error");
      },

      onAuthorizer: (channelName, socketId, options) async {
        final response = await http.post(
          Uri.parse('${BaseUrl.base_url}broadcasting/auth'),
          headers: {
            'Authorization': 'Bearer $_token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'socket_id': socketId,
            'channel_name': channelName,
          }),
        );

        print("AUTH RESPONSE: ${response.body}");
        return jsonDecode(response.body);
      },
    );
    await _pusher.connect();

    await _pusher.subscribe(
      channelName: _channelName,
      onEvent: (event) {
        print('PUSHER EVENT: ${event.eventName}');
        print('PUSHER DATA: ${event.data}');

        if (event.eventName == 'booking.message') {
          final data = jsonDecode(event.data);

          if (data['sender_id'] == _myUserId) {
            return;
          }
          setState(() {
            _messages.add({
              'id': data['id'],
              'message': data['message'],
              'sender_id': data['sender_id'],
            });
          });
        }
      },
    );

    print('SUBSCRIBED TO $_channelName');
  }



  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final text = _controller.text;
    _controller.clear();


    setState(() {
      _messages.add({
        'message': text,
        'sender_id': _myUserId,
      });
    });
    //print(text);
    await http.post(
      Uri.parse('${BaseUrl.base_url}api/message/${widget.bookingId}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',},
      body: jsonEncode({'message': text}),
    );
  }

  @override
  void dispose() {
    if (widget.isAccepted) {
      _pusher.unsubscribe(channelName: 'private-book.${widget.bookingId}');

      _pusher.disconnect();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isAccepted) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Center(
          child: Text(
            'Chat is available only after the request is accepted.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Chat with Landlord')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['sender_id'] == _myUserId;
                print(msg['yours']);

                return Align(
                  alignment:
                  isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.teal : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg['message'],
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
