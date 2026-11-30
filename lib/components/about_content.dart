import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutContent extends StatelessWidget {
  const AboutContent({super.key, required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset('assets/icon.png', width: 100),
        const SizedBox(height: 10),
        const Text(
          'BitFlow',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 3),
        Text(version, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 20),
        InkWell(
          mouseCursor: SystemMouseCursors.click,
          onTap: () =>
              launchUrl(Uri.parse('https://github.com/Zhoucheng133/bitflow')),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: .min,
            children: [
              const FaIcon(FontAwesomeIcons.github, size: 15),
              const SizedBox(width: 5),
              Text('projUrl'.tr, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          mouseCursor: SystemMouseCursors.click,
          onTap: () => showLicensePage(
            applicationName: 'BitFlow',
            applicationVersion: version,
            context: context,
          ),
          child: Row(
            mainAxisSize: .min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FaIcon(FontAwesomeIcons.certificate, size: 15),
              const SizedBox(width: 5),
              Text('license'.tr, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}
