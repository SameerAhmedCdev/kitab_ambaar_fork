import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // Safe URL launcher
  Future<void> _launchLink(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Cannot open the link.')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error opening the link.')));
      }
    }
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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Banner Image with error handling
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              "assets/images/aboutBanner.png",
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.25,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: MediaQuery.of(context).size.height * 0.25,
                color: Colors.grey.shade300,
                child: const Center(
                  child: Icon(Icons.error, size: 50, color: Colors.red),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _title("KitabAmbaar — About"),
          _desc(
            "Kitab Ambaar is a project of Balochi Academy. This website comprises a huge collection of Balochi Books, monthly prediocals magazines, Dictionaries, Literary and research journals published by different publishers, institutions.\n\n"
            "This website is first of its kind where thousands of Books are available for reading and reference material.\n\n"
            "The purpose of this website is to develop a large text data of Balochi Language and literature for research and educational objectives.",
          ),
          const SizedBox(height: 28),
          _title("Balochi Academy — About"),
          const SizedBox(height: 12),
          _infoCard(
            context,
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
            context,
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
            image: "assets/membersimages/habatan.png",
            name: "Habitan Umer",
            role: "Chairman — Balochi Academy",
            description:
                "Habitan Umer has been with the Balochi Academy since 2007 as Publication Secretary and Vice Chairman, and he serves as Chairman, leading the Academy in its key ongoing mission.",
          ),
          _teamCard(
            image: "assets/membersimages/imran.png",
            name: "Imran Ali",
            role: "Developer & IT Consultant",
            description:
                "Mr. Imran works with organizations to create modern solutions that improve services and help clients achieve better results through effective digital innovation.",
          ),
          _teamCard(
            image: "assets/membersimages/ifti.png",
            name: "Iftikhar Zehri",
            role: "Developer & IT Assistant",
            description:
                "Mr. Iftikhar supports the Balochi Academy's NLP for Balochi Language Project , helping develop tools and resources that advance Balochi language technology for future generations.",
          ),
          _teamCard(
            image: "assets/membersimages/muzamil.png",
            name: "Muzamil Baloch",
            role: "IT Officer — Balochi Academy",
            description:
                "Muzamil Baloch is the IT Officer at the Balochi Academy, enhancing digital systems to connect Balochi heritage with technology for broader cultural access.",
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
              "Developed by Iftikhar Zehri & Sameer Atta",
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: Colors.teal.shade900,
    ),
  );

  Widget _desc(String text) {
    return Text.rich(
      TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 16,
          height: 1.55,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.justify,
    );
  }

  Widget _infoCard(BuildContext context, Widget child, {bool contact = false}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.2),
            blurRadius: 15,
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
            _infoRow(context, Icons.location_on_rounded, "Adalat Road, Quetta"),
            _infoRow(
              context,
              Icons.email_rounded,
              "balochiacademy@gmail.com",
              url: "mailto:balochiacademy@gmail.com",
            ),
            _infoRow(
              context,
              Icons.phone_rounded,
              "+92 81 2829566",
              url: "tel:+92812829566",
            ),
            _infoRow(
              context,
              Icons.language_rounded,
              "balochiacademy.org",
              url: "https://balochiacademy.org",
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String text, {
    String? url,
  }) {
    return InkWell(
      onTap: url != null ? () => _launchLink(context, url) : null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.teal, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: SelectableText(
                text,
                style: const TextStyle(fontSize: 15.5),
              ),
            ),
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
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundImage: AssetImage(image),
            onBackgroundImageError: (_, __) {}, // prevents crash
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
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
                Text(
                  description,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
