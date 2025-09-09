import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const QuoteApp());
}

class QuoteApp extends StatelessWidget {
  const QuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Random Quote Generator",
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const QuotePage(),
    );
  }
}

class QuotePage extends StatefulWidget {
  const QuotePage({super.key});

  @override
  State<QuotePage> createState() => _QuotePageState();
}

class _QuotePageState extends State<QuotePage> {
  // 20+ Quotes List
  final List<Map<String, String>> quotes = [
    {"text": "The best way to predict the future is to create it.", "author": "Abraham Lincoln"},
    {"text": "Do what you can, with what you have, where you are.", "author": "Theodore Roosevelt"},
    {"text": "Happiness depends upon ourselves.", "author": "Aristotle"},
    {"text": "It always seems impossible until it’s done.", "author": "Nelson Mandela"},
    {"text": "In the middle of every difficulty lies opportunity.", "author": "Albert Einstein"},
    {"text": "Dream big and dare to fail.", "author": "Norman Vaughan"},
    {"text": "Act as if what you do makes a difference. It does.", "author": "William James"},
    {"text": "Success is not in what you have, but who you are.", "author": "Bo Bennett"},
    {"text": "Believe you can and you're halfway there.", "author": "Theodore Roosevelt"},
    {"text": "Start where you are. Use what you have. Do what you can.", "author": "Arthur Ashe"},
    {"text": "Turn your wounds into wisdom.", "author": "Oprah Winfrey"},
    {"text": "Everything you can imagine is real.", "author": "Pablo Picasso"},
    {"text": "What we think, we become.", "author": "Buddha"},
    {"text": "With the new day comes new strength and new thoughts.", "author": "Eleanor Roosevelt"},
    {"text": "Stay hungry, stay foolish.", "author": "Steve Jobs"},
    {"text": "Life is what happens when you’re busy making other plans.", "author": "John Lennon"},
    {"text": "Keep going. Be all in.", "author": "Bryan Hutchinson"},
    {"text": "Do not wait to strike till the iron is hot; but make it hot by striking.", "author": "William Butler Yeats"},
    {"text": "A goal without a plan is just a wish.", "author": "Antoine de Saint-Exupéry"},
    {"text": "Doubt kills more dreams than failure ever will.", "author": "Suzy Kassem"},
  ];

  int index = 0;
  int lastIndex = -1;

  void showNewQuote() {
    final random = Random();
    int newIndex;
    // ensure new index ≠ last index (no immediate repeat)
    do {
      newIndex = random.nextInt(quotes.length);
    } while (newIndex == lastIndex);

    setState(() {
      index = newIndex;
      lastIndex = newIndex;
    });
  }

  @override
  void initState() {
    super.initState();
    showNewQuote(); // App start pe hi random quote dikhayega
  }

  @override
  Widget build(BuildContext context) {
    final quote = quotes[index];
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: const Text("Random Quote Generator"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Quote Text
              Text(
                '"${quote["text"]}"',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontStyle: FontStyle.italic,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 15),
              // Author Name
              Text(
                "- ${quote["author"]}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 30),
              // New Quote Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.blue,
                ),
                onPressed: showNewQuote,
                child: const Text(
                  "New Quote",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
