import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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

  void _launchEmail(String email) async {
    final Uri uri = Uri(scheme: 'mailto', path: email);
    await launchUrl(uri);
  }

  void _launchPhone(String phone) async {
    final Uri uri = Uri(scheme: 'tel', path: phone);
    await launchUrl(uri);
  }

  void _launchWhatsApp(String phone) async {
    final Uri url = Uri.parse("https://wa.me/$phone");
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  void _sendMessageLocally() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("✅ Thank you! We will get back to you soon."),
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
      appBar: AppBar(
        title: Text(
          'Contact Us',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.teal.withOpacity(0.80),
        centerTitle: true,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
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
            children: [
              _headerCard(),
              const SizedBox(height: 20),
              _contactSection(),
              const SizedBox(height: 25),
              _addressCard(),
              const SizedBox(height: 25),
              _formSection(),
              SizedBox(height: 120,)
            ],
          ),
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
            fontSize: 22, fontWeight: FontWeight.bold,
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
          _infoTile(Icons.email_rounded, "Primary Email", "kitabambaar@gmail.com",
                  () => _launchEmail("kitabambaar@gmail.com")),
          _infoTile(Icons.email_outlined, "Academy", "balochiacademy@gmail.com",
                  () => _launchEmail("balochiacademy@gmail.com")),
          _infoTile(Icons.phone, "Office", "+923368011150",
                  () => _launchPhone("+923368011150")),
          _infoTile(Icons.phone_forwarded_rounded, "Support", "+923378100873",
                  () => _launchPhone("+923378100873")),
          const SizedBox(height: 8),
          _whatsappButton(),
        ],
      ),
    );
  }
  Widget _whatsappButton() {
    return SizedBox(
      width: double.infinity, // ✅ make button full-width
      child: ElevatedButton(
        onPressed: () => _launchWhatsApp("+923368011150"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center, // ✅ center content
          children: [
            Container(  height: 24,
              width: 24,
              child: Image.asset(
                'lib/assets/images/whatsapp.png', // ✅ correct asset path
                height: 24,
                width: 24,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                "Chat on WhatsApp",
                maxLines: 1,
                overflow: TextOverflow.ellipsis, // ✅ prevents overflow
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _addressCard() {
    return _glassContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.location_pin, color: Colors.teal, size: 30),
          SizedBox(width: 10),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Balochi Academy",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),Text(
                  "Adalat Road, Quetta, Balochistan",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _formSection() {
    return _glassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Send us a message",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,color: Colors.white),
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
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.2),
            blurRadius: 15, offset: const Offset(0, 6),
          )
        ],
      ),
      child: child,
    );
  }

  Widget _infoTile(IconData icon, String title, String value, VoidCallback onTap) {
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
            )
          ],
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller,
      {bool email = false, int maxLines = 1}) {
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
          fillColor: Colors.teal.withOpacity(0.06),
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
