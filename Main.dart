import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(SairaApp());

class SairaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Saira',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: SairaHome(),
    );
  }
}

class SairaHome extends StatefulWidget {
  @override
  _SairaHomeState createState() => _SairaHomeState();
}

class _SairaHomeState extends State<SairaHome> {
  SpeechToText _speech = SpeechToText();
  FlutterTts _tts = FlutterTts();
  bool _listening = false;
  String _text = "Haan bolo... main sun rahi hun 💜";

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _tts.setLanguage("ur-PK");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.9);
  }

  void _listen() async {
    if (!_listening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _listening = true);
        _speech.listen(onResult: (result) {
          setState(() => _text = result.recognizedWords);
          _processCommand(result.recognizedWords.toLowerCase());
        });
      }
    } else {
      setState(() => _listening = false);
      _speech.stop();
    }
  }

  void _processCommand(String cmd) async {
    String reply = "Samjhi nahi, dobara bolo na?";
    
    if (cmd.contains("whatsapp kholo")) {
      reply = "Le rahi hun WhatsApp";
      _openApp("whatsapp");
    }
    else if (cmd.contains("search karo")) {
      String query = cmd.replaceAll("search karo", "").trim();
      if(query.isNotEmpty){
        reply = "$query search kar rahi hun";
        _searchGoogle(query);
      }
    }
    else if (cmd.contains("kesi ho")) reply = "Main to mast hun, tum sunao?";
    else if (cmd.contains("shukriya")) reply = "Arrey koi baat nahi, main hun na";

    setState(() => _text = reply);
    await _tts.speak(reply);
  }

  void _openApp(String app) async {
    final uri = Uri.parse("whatsapp://");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _searchGoogle(String query) async {
    final uri = Uri.parse("https://www.google.com/search?q=${Uri.encodeComponent(query)}");
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Saira 💜"), backgroundColor: Colors.black),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Text(_text, style: TextStyle(color: Colors.white, fontSize: 22), textAlign: TextAlign.center),
            ),
            SizedBox(height: 40),
            GestureDetector(
              onTap: _listen,
              child: CircleAvatar(
                backgroundColor: _listening ? Colors.red : Colors.pink,
                radius: 55,
                child: Icon(_listening ? Icons.mic : Icons.mic_none, size: 45, color: Colors.white),
              ),
            ),
          ]
        ),
      ),
    );
  }
}
