import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';

class VersionInfo extends StatefulWidget {
  const VersionInfo({super.key});

  @override
  State<VersionInfo> createState() => _VersionInfoState();
}

class _VersionInfoState extends State<VersionInfo> {
  String version = '...';

  @override
  void initState() {
    super.initState();
    getVersion();
  }

  Future<void> getVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();

      if (!mounted) return;

      setState(() {
        version = info.version.isEmpty ? 'N/A' : info.version;
      });
    } catch (e) {
      if (!mounted) return;
      debugPrint('PackageInfo error: $e');
      setState(() {
        version = 'N/A';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocalizationProvider>().loc;
    return Text(
      '${loc.appVersion} $version',
      style: TextStyle(color: Colors.grey[600]),
    );
  }
}
