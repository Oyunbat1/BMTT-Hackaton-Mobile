import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_config.dart';
import '../service/api_client.dart';
import '../theme/app_theme.dart';

/// Round profile photo, or the name's initials when there is none.
/// [version] is the photo's change time from /api/me (null = no photo); it is also the cache key.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.version, this.size = 48});

  final String name;
  final int? version;
  final double size;

  String get _initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+')).where((String p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    // "Б. Энхтуяа" reads better as "Э" than "БЭ": prefer the given name.
    return parts.last.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final Widget initials = Container(
      alignment: Alignment.center,
      color: const Color(0xFFE6EEFF),
      child: Text(
        _initials,
        style: TextStyle(color: AppColors.primary, fontSize: size * 0.4, fontWeight: FontWeight.w800),
      ),
    );
    return Semantics(
      image: true,
      label: version == null ? 'Профайл зураггүй' : 'Профайл зураг',
      excludeSemantics: true,
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: version == null
              ? initials
              : DarkMode.photo(
                  Image.network(
                    '${AppConfig.apiUrl}/api/me/avatar?v=$version',
                    headers: Get.find<ApiClient>().authHeaders,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => initials,
                  ),
                ),
        ),
      ),
    );
  }
}
