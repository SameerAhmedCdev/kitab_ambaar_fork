import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _launchLink(String url) {
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About Us',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.withOpacity(0.80),
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white,
              Colors.teal.shade200,
              Colors.teal.shade200,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  "lib/assets/images/aboutBanner.png",
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),

              _title("KitabAmbaar — About"),
              _desc(
                "Kitab Ambaar is a project of Balochi Academy. This website offers a huge collection of Balochi books, monthly periodicals, dictionaries, research journals and literary publications.\n\n"
                    "It is the first digital Balochi archive providing thousands of books for reading and research.\n\n"
                    "The core purpose of this initiative is to create a vast digital text resource to support Balochi language research, education, and preservation.",
              ),

              const SizedBox(height: 28),

              _title("Balochi Academy — About"),
              const SizedBox(height: 12),
              _infoCard(
                _desc(
                  "The Balochi Academy, Quetta, founded in 1961, is one of the oldest registered literary and cultural organizations working for the development of the Balochi language, art, and culture.\n\n"
                      "A non-political institution run by volunteer intellectuals — preserving literature, identity, and heritage while supporting research and collaboration.",
                ),
                contact: true,
              ),

              const SizedBox(height: 28),

              _title("Balochi NLP Research Project"),
              const SizedBox(height: 12),
              _infoCard(
                _desc(
                  "This research initiative focuses on:\n\n"
                      "• Balochi Text Corpus Development\n"
                      "• Machine Translation & Speech Technology\n"
                      "• OCR for Balochi script\n"
                      "• Spell Checker & Grammar Tools\n\n"
                      "Kitab Ambaar plays a key role by providing large digital text data for computational linguistics.",
                ),
              ),

              const SizedBox(height: 28),

              _title("Our Team"),
              const SizedBox(height: 20),

              _teamCard(
                image: "lib/assets/membersimages/habatan.png",
                name: "Habitan Umer",
                role: "Chairman — Balochi Academy",
                description: "Coordinator of Balochi NLP Project — leading modernization efforts.",
              ),
              _teamCard(
                image: "lib/assets/membersimages/imran.png",
                name: "Imran Ali",
                role: "Developer & IT Consultant",
                description: "Providing technological development and strategy.",
              ),
              _teamCard(
                image: "lib/assets/membersimages/ifti.png",
                name: "Iftikhar Zehri",
                role: "Developer & IT Assistant",
                description: "Contributing in digital library design and development.",
              ),
              _teamCard(
                image: "lib/assets/membersimages/muzamil.png",
                name: "Muzamil Baloch",
                role: "IT Officer — Balochi Academy",
                description: "Supporting digital infrastructure and maintenance.",
              ),

              const SizedBox(height: 40),
              Center(
                child: Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
              Center(
                child: Text(
                  "© 2025 Kitab Ambaar — All rights reserved",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
              Center(
                child: Text(
                  "Developed by Iftikhar Zehri",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ UI Helpers
  Widget _title(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: Colors.teal.shade900,
    ),
  );

  Widget _desc(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 16,
      height: 1.55,
      color: Colors.black87,
    ),
    textAlign: TextAlign.justify,
  );

  Widget _infoCard(Widget child, {bool contact = false}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.78),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          if (contact) ...[
            const SizedBox(height: 12),
            _infoRow(Icons.location_on_rounded, "Adalat Road, Quetta"),
            _infoRow(Icons.email_rounded, "balochiacademy@gmail.com",
                url: "mailto:balochiacademy@gmail.com"),
            _infoRow(Icons.phone_rounded, "+92 81 2829566",
                url: "tel:+92812829566"),
            _infoRow(Icons.language_rounded, "balochiacademy.org",
                url: "https://balochiacademy.org"),
          ]
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {String? url}) {
    return InkWell(
      onTap: url != null ? () => _launchLink(url) : null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.teal, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 15.5))),
          ],
        ),
      ),
    );
  }

  Widget _teamCard({
    required String image,
    required String name,
    required String role,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 34, backgroundImage: AssetImage(image)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.teal.shade700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(description,
                    style: const TextStyle(fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
