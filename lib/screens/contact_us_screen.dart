import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _messageCtrl = TextEditingController();

  // Safe launch utility
  Future<void> _safeLaunch(Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("⚠️ Could not open link"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _launchEmail(String email) =>
      _safeLaunch(Uri(scheme: 'mailto', path: email));
  void _launchPhone(String phone) =>
      _safeLaunch(Uri(scheme: 'tel', path: phone));
  void _launchWhatsApp(String phone) =>
      _safeLaunch(Uri.parse("https://wa.me/$phone"));
  void _launchURL(String url) => _safeLaunch(Uri.parse(url));
  void _openMap(String query) => _safeLaunch(
    Uri.parse("https://www.google.com/maps/search/?api=1&query=$query"),
  );

  void _sendMessageLocally() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "✅ Thank you! We will get back to you soon.",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.teal,
      ),
    );
    _nameCtrl.clear();
    _emailCtrl.clear();
    _messageCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Contact Us',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.withAlpha(205),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _headerCard(),
            const SizedBox(height: 20),
            _contactSection(),
            const SizedBox(height: 25),
            _addressCard(),
            const SizedBox(height: 25),
            _socialMediaSection(),
            const SizedBox(height: 25),
            _formSection(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _headerCard() {
    return Column(
      children: const [
        Icon(Icons.support_agent_rounded, size: 85, color: Colors.teal),
        SizedBox(height: 10),
        Text(
          "We’re listening!",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
        SizedBox(height: 6),
        Text(
          "Get in touch with us anytime 📩",
          style: TextStyle(color: Colors.teal, fontSize: 15),
        ),
      ],
    );
  }

  Widget _contactSection() {
    return _glassContainer(
      child: Column(
        children: [
          _infoTile(
            Icons.email_rounded,
            "Primary Email",
            "kitabambaar@gmail.com",
            () => _launchEmail("kitabambaar@gmail.com"),
          ),
          _infoTile(
            Icons.email_outlined,
            "Balochi Academy",
            "balochiacademy@gmail.com",
            () => _launchEmail("balochiacademy@gmail.com"),
          ),
          _infoTile(
            Icons.phone,
            "Office",
            "+923368011150",
            () => _launchPhone("+923368011150"),
          ),
          _infoTile(
            Icons.phone_forwarded_rounded,
            "Support",
            "+923378100873",
            () => _launchPhone("+923378100873"),
          ),
          const SizedBox(height: 8),
          _whatsappButton(),
        ],
      ),
    );
  }

  Widget _whatsappButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _launchWhatsApp("+923368011150"),
        icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white),
        label: const Text(
          "Chat on WhatsApp",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal[600],
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
        ),
      ),
    );
  }

  Widget _addressCard() {
    return _glassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.location_pin, color: Colors.teal, size: 30),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Balochi Academy",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Adalat Road, Quetta, Balochistan",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _openMap("balochi+academy+quetta"),
              icon: const Icon(Icons.location_on_outlined, color: Colors.teal),
              label: const Text(
                "Open in Maps",
                style: TextStyle(
                  color: Colors.teal,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialMediaSection() {
    return _glassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Follow us",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _socialIcon(
                FontAwesomeIcons.facebookF,
                "https://www.facebook.com/BalochiacademyQuetta/",
              ),
              _socialIcon(
                FontAwesomeIcons.xTwitter,
                "https://x.com/Balochi_Academy",
              ),
              _socialIcon(
                FontAwesomeIcons.youtube,
                "https://www.youtube.com/@balochiacademyqta",
              ),
              _socialIcon(FontAwesomeIcons.globe, "https://kitabambaar.com"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _socialIcon(IconData icon, String url) {
    return InkWell(
      onTap: () => _launchURL(url),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.teal.withAlpha(25),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 28, color: Colors.teal.shade700),
      ),
    );
  }

  Widget _formSection() {
    return _glassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Send us a message",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                _inputField("Full Name", _nameCtrl),
                _inputField("Email", _emailCtrl, email: true),
                _inputField("Your Message", _messageCtrl, maxLines: 3),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _sendMessageLocally,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      "Submit",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(250),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _infoTile(
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.teal.shade700),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                "$title\n$value",
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
    String label,
    TextEditingController controller, {
    bool email = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: (v) {
          if (v == null || v.isEmpty) return "Required";
          if (email && !v.contains("@")) return "Enter valid email";
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.teal.withAlpha(10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.teal, width: 2),
          ),
        ),
      ),
    );
  }
}
