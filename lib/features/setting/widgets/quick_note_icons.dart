import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Icon kinds ──────────
enum _IconKind { lucide, svg }

// ────────── Icon entry ──────────
class _IconEntry {
  // Lucide icons
  const _IconEntry.lucide(this.name, this.icon)
    : kind = _IconKind.lucide,
      svgAsset = null,
      brandColor = null;

  // SVG icons
  const _IconEntry.svg(this.name, this.svgAsset, this.brandColor)
    : kind = _IconKind.svg,
      icon = null;

  final _IconKind kind;
  final String name;
  final IconData? icon;
  final String? svgAsset;
  final Color? brandColor;

  String get key => '${kind.name}:$name';
}

// ────────── Icon catalogs ──────────
const List<_IconEntry> _lucideIcons = [
  _IconEntry.lucide('home', LucideIcons.home),
  _IconEntry.lucide('wallet', LucideIcons.wallet),
  _IconEntry.lucide('wallet2', LucideIcons.wallet2),
  _IconEntry.lucide('banknote', LucideIcons.banknote),
  _IconEntry.lucide('coins', LucideIcons.coins),
  _IconEntry.lucide('creditCard', LucideIcons.creditCard),
  _IconEntry.lucide('landmark', LucideIcons.landmark),
  _IconEntry.lucide('piggyBank', LucideIcons.piggyBank),
  _IconEntry.lucide('vault', LucideIcons.vault),
  _IconEntry.lucide('gem', LucideIcons.gem),
  _IconEntry.lucide('receipt', LucideIcons.receipt),
  _IconEntry.lucide('shoppingCart', LucideIcons.shoppingCart),
  _IconEntry.lucide('shoppingBag', LucideIcons.shoppingBag),
  _IconEntry.lucide('store', LucideIcons.store),
  _IconEntry.lucide('tag', LucideIcons.tag),
  _IconEntry.lucide('percent', LucideIcons.percent),
  _IconEntry.lucide('dollarSign', LucideIcons.dollarSign),
  _IconEntry.lucide('circleDollarSign', LucideIcons.circleDollarSign),
  _IconEntry.lucide('handCoins', LucideIcons.handCoins),
  _IconEntry.lucide('utensils', LucideIcons.utensils),
  _IconEntry.lucide('coffee', LucideIcons.coffee),
  _IconEntry.lucide('pizza', LucideIcons.pizza),
  _IconEntry.lucide('beer', LucideIcons.beer),
  _IconEntry.lucide('wine', LucideIcons.wine),
  _IconEntry.lucide('milk', LucideIcons.milk),
  _IconEntry.lucide('croissant', LucideIcons.croissant),
  _IconEntry.lucide('cakeSlice', LucideIcons.cakeSlice),
  _IconEntry.lucide('iceCreamCone', LucideIcons.iceCreamCone),
  _IconEntry.lucide('cookie', LucideIcons.cookie),
  _IconEntry.lucide('candy', LucideIcons.candy),
  _IconEntry.lucide('sandwich', LucideIcons.sandwich),
  _IconEntry.lucide('hamburger', LucideIcons.hamburger),
  _IconEntry.lucide('drumstick', LucideIcons.drumstick),
  _IconEntry.lucide('fish', LucideIcons.fish),
  _IconEntry.lucide('car', LucideIcons.car),
  _IconEntry.lucide('fuel', LucideIcons.fuel),
  _IconEntry.lucide('bus', LucideIcons.bus),
  _IconEntry.lucide('train', LucideIcons.train),
  _IconEntry.lucide('tramFront', LucideIcons.tramFront),
  _IconEntry.lucide('bike', LucideIcons.bike),
  _IconEntry.lucide('scooter', LucideIcons.scooter),
  _IconEntry.lucide('plane', LucideIcons.plane),
  _IconEntry.lucide('ship', LucideIcons.ship),
  _IconEntry.lucide('heart', LucideIcons.heart),
  _IconEntry.lucide('star', LucideIcons.star),
  _IconEntry.lucide('gift', LucideIcons.gift),
  _IconEntry.lucide('trophy', LucideIcons.trophy),
  _IconEntry.lucide('target', LucideIcons.target),
  _IconEntry.lucide('zap', LucideIcons.zap),
  _IconEntry.lucide('flame', LucideIcons.flame),
  _IconEntry.lucide('thumbsUp', LucideIcons.thumbsUp),
  _IconEntry.lucide('smile', LucideIcons.smile),
  _IconEntry.lucide('briefcase', LucideIcons.briefcase),
  _IconEntry.lucide('graduationCap', LucideIcons.graduationCap),
  _IconEntry.lucide('bookOpen', LucideIcons.bookOpen),
  _IconEntry.lucide('music', LucideIcons.music),
  _IconEntry.lucide('music2', LucideIcons.music2),
  _IconEntry.lucide('music3', LucideIcons.music3),
  _IconEntry.lucide('music4', LucideIcons.music4),
  _IconEntry.lucide('listMusic', LucideIcons.listMusic),
  _IconEntry.lucide('podcast', LucideIcons.podcast),
  _IconEntry.lucide('radio', LucideIcons.radio),
  _IconEntry.lucide('headphones', LucideIcons.headphones),
  _IconEntry.lucide('speaker', LucideIcons.speaker),
  _IconEntry.lucide('mic', LucideIcons.mic),
  _IconEntry.lucide('film', LucideIcons.film),
  _IconEntry.lucide('clapperboard', LucideIcons.clapperboard),
  _IconEntry.lucide('tv', LucideIcons.tv),
  _IconEntry.lucide('monitorPlay', LucideIcons.monitorPlay),
  _IconEntry.lucide('gamepad2', LucideIcons.gamepad2),
  _IconEntry.lucide('dumbbell', LucideIcons.dumbbell),
  _IconEntry.lucide('stethoscope', LucideIcons.stethoscope),
  _IconEntry.lucide('pill', LucideIcons.pill),
  _IconEntry.lucide('baby', LucideIcons.baby),
  _IconEntry.lucide('dog', LucideIcons.dog),
  _IconEntry.lucide('cat', LucideIcons.cat),
  _IconEntry.lucide('treePine', LucideIcons.treePine),
  _IconEntry.lucide('sprout', LucideIcons.sprout),
  _IconEntry.lucide('flower2', LucideIcons.flower2),
  _IconEntry.lucide('leaf', LucideIcons.leaf),
  _IconEntry.lucide('sun', LucideIcons.sun),
  _IconEntry.lucide('moon', LucideIcons.moon),
  _IconEntry.lucide('cloud', LucideIcons.cloud),
  _IconEntry.lucide('snowflake', LucideIcons.snowflake),
  _IconEntry.lucide('umbrella', LucideIcons.umbrella),
  _IconEntry.lucide('phone', LucideIcons.phone),
  _IconEntry.lucide('mail', LucideIcons.mail),
  _IconEntry.lucide('messageCircle', LucideIcons.messageCircle),
  _IconEntry.lucide('users', LucideIcons.users),
  _IconEntry.lucide('calendar', LucideIcons.calendar),
  _IconEntry.lucide('clock', LucideIcons.clock),
  _IconEntry.lucide('alarmClock', LucideIcons.alarmClock),
  _IconEntry.lucide('camera', LucideIcons.camera),
  _IconEntry.lucide('image', LucideIcons.image),
  _IconEntry.lucide('mapPin', LucideIcons.mapPin),
  _IconEntry.lucide('flag', LucideIcons.flag),
  _IconEntry.lucide('bookmark', LucideIcons.bookmark),
];

// ────────── Icons for brands (SVG brand logos) ──────────
const List<_IconEntry> _brandIcons = [
  _IconEntry.svg('youtube', 'youtube.svg', Color(0xFFFF0000)),
  _IconEntry.svg('spotify', 'spotify.svg', Color(0xFF1ED760)),
  _IconEntry.svg('twitch', 'twitch.svg', Color(0xFF9146FF)),
  _IconEntry.svg('facebook', 'facebook.svg', Color(0xFF0866FF)),
  _IconEntry.svg('instagram', 'instagram.svg', Color(0xFFFF0069)),
  _IconEntry.svg('twitter', 'twitter.svg', Color(0xFF000000)),
  _IconEntry.svg('xTwitter', 'xTwitter.svg', Color(0xFF000000)),
  _IconEntry.svg('linkedin', 'linkedin.svg', Color(0xFF0A66C2)),
  _IconEntry.svg('github', 'github.svg', Color(0xFF181717)),
  _IconEntry.svg('gitlab', 'gitlab.svg', Color(0xFFFC6D26)),
  _IconEntry.svg('bitbucket', 'bitbucket.svg', Color(0xFF0052CC)),
  _IconEntry.svg('discord', 'discord.svg', Color(0xFF5865F2)),
  _IconEntry.svg('telegram', 'telegram.svg', Color(0xFF26A5E4)),
  _IconEntry.svg('whatsapp', 'whatsapp.svg', Color(0xFF25D366)),
  _IconEntry.svg('slack', 'slack.svg', Color(0xFF4A154B)),
  _IconEntry.svg('figma', 'figma.svg', Color(0xFFF24E1E)),
  _IconEntry.svg('dribbble', 'dribbble.svg', Color(0xFFEA4C89)),
  _IconEntry.svg('behance', 'behance.svg', Color(0xFF1769FF)),
  _IconEntry.svg('medium', 'medium.svg', Color(0xFF000000)),
  _IconEntry.svg('reddit', 'reddit.svg', Color(0xFFFF4500)),
  _IconEntry.svg('pinterest', 'pinterest.svg', Color(0xFFBD081C)),
  _IconEntry.svg('snapchat', 'snapchat.svg', Color(0xFFFFFC00)),
  _IconEntry.svg('tiktok', 'tiktok.svg', Color(0xFF000000)),
  _IconEntry.svg('vimeo', 'vimeo.svg', Color(0xFF1AB7EA)),
  _IconEntry.svg('zoom', 'zoom.svg', Color(0xFF0B5CFF)),
  _IconEntry.svg('google', 'google.svg', Color(0xFF4285F4)),
  _IconEntry.svg('chrome', 'chrome.svg', Color(0xFF4285F4)),
  _IconEntry.svg('android', 'android.svg', Color(0xFF3DDC84)),
  _IconEntry.svg('apple', 'apple.svg', Color(0xFF000000)),
  _IconEntry.svg('microsoft', 'microsoft.svg', Color(0xFF5E5E5E)),
  _IconEntry.svg('windows', 'windows.svg', Color(0xFF0078D4)),
  _IconEntry.svg('amazon', 'amazon.svg', Color(0xFFFF9900)),
  _IconEntry.svg('paypal', 'paypal.svg', Color(0xFF002991)),
  _IconEntry.svg('ccVisa', 'ccVisa.svg', Color(0xFF1A1F71)),
  _IconEntry.svg('ccMastercard', 'ccMastercard.svg', Color(0xFFEB001B)),
  _IconEntry.svg('ccPaypal', 'ccPaypal.svg', Color(0xFF002991)),
  _IconEntry.svg('steam', 'steam.svg', Color(0xFF000000)),
  _IconEntry.svg('playstation', 'playstation.svg', Color(0xFF0070D1)),
  _IconEntry.svg('xbox', 'xbox.svg', Color(0xFF107C10)),
  _IconEntry.svg('battleNet', 'battleNet.svg', Color(0xFF4381C3)),
  _IconEntry.svg('dropbox', 'dropbox.svg', Color(0xFF0061FF)),
  _IconEntry.svg('trello', 'trello.svg', Color(0xFF0052CC)),
  _IconEntry.svg('notion', 'notion.svg', Color(0xFF000000)),
  _IconEntry.svg('evernote', 'evernote.svg', Color(0xFF00A82D)),
  _IconEntry.svg('ebay', 'ebay.svg', Color(0xFFE53238)),
  _IconEntry.svg('etsy', 'etsy.svg', Color(0xFFF16521)),
  _IconEntry.svg('shopify', 'shopify.svg', Color(0xFF7AB55C)),
  _IconEntry.svg('wordpress', 'wordpress.svg', Color(0xFF21759B)),
  _IconEntry.svg('line', 'line.svg', Color(0xFF00C300)),
  _IconEntry.svg('signal', 'signal.svg', Color(0xFF3B45FD)),
  _IconEntry.svg('bluesky', 'bluesky.svg', Color(0xFF1185FE)),
  _IconEntry.svg('threads', 'threads.svg', Color(0xFF000000)),
  _IconEntry.svg('mastodon', 'mastodon.svg', Color(0xFF6364FF)),
  _IconEntry.svg('cashApp', 'cashApp.svg', Color(0xFF00C244)),
  _IconEntry.svg('venmo', 'venmo.svg', Color(0xFF008CFF)),
  _IconEntry.svg('square', 'square.svg', Color(0xFF3E4348)),
  _IconEntry.svg('netflix', 'netflix.svg', Color(0xFFE50914)),
  _IconEntry.svg('hbo', 'hbo.svg', Color(0xFF8A2BE2)),
  _IconEntry.svg('max', 'max.svg', Color(0xFF0B5CFF)),
  _IconEntry.svg('crunchyroll', 'crunchyroll.svg', Color(0xFFF47521)),
  _IconEntry.svg('appletv', 'appletv.svg', null),
];

// ────────── Icon key to entry mapping ──────────
final Map<String, _IconEntry> _iconByKey = {
  for (final e in [..._lucideIcons, ..._brandIcons]) e.key: e,
  // Legacy keys: brand icons used to be Font Awesome (`fa:<name>`)
  for (final e in _brandIcons) 'fa:${e.name}': e,
};

/// Resolve a stored icon key (e.g. `lucide:home`, `fa:youtube`, `svg:netflix`)
/// to a widget. Returns null when [key] is null or unknown.
Widget? buildQuickNoteIcon(String? key, {required double size, Color? color}) {
  if (key == null) return null;
  final entry = _iconByKey[key];
  if (entry == null) return null;

  switch (entry.kind) {
    case _IconKind.lucide:
      return Icon(entry.icon, size: size, color: color);
    case _IconKind.svg:
      return SvgPicture.asset(
        'assets/brand_icons/${entry.svgAsset}',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(
          entry.brandColor ?? color ?? Colors.black,
          BlendMode.srcIn,
        ),
      );
  }
}

/// Show the icon picker dialog. Returns the selected icon key, or null.
Future<String?> showQuickNoteIconPicker(BuildContext context) {
  final theme = Theme.of(context);
  final loc = context.read<LocalizationProvider>().loc;

  return showDialog<String>(
    context: context,
    builder: (dialogContext) => DefaultTabController(
      length: 2,
      child: AlertDialog(
        backgroundColor: theme.scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),

        title: Text(
          loc.icon,
          style: TextStyle(
            fontSize: 16.sp,
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),

        content: SizedBox(
          width: 320,
          height: 360,
          child: Column(
            children: [
              TabBar(
                labelColor: theme.colorScheme.primary,
                unselectedLabelColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.6,
                ),
                indicatorColor: theme.colorScheme.primary,
                tabs: [
                  Tab(text: loc.icons),
                  Tab(text: loc.brands),
                ],
              ),
              const SizedBox(height: 8),

              Expanded(
                child: TabBarView(
                  children: [
                    _IconGrid(
                      entries: _lucideIcons,
                      onSelected: (key) => Navigator.pop(dialogContext, key),
                    ),

                    _IconGrid(
                      entries: _brandIcons,
                      onSelected: (key) => Navigator.pop(dialogContext, key),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(loc.cancel),
          ),
        ],
      ),
    ),
  );
}

// ────────── Icon grid ──────────
class _IconGrid extends StatelessWidget {
  final List<_IconEntry> entries;
  final ValueChanged<String> onSelected;

  const _IconGrid({required this.entries, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
        childAspectRatio: 1,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: () => onSelected(entry.key),
          child: Center(
            child: buildQuickNoteIcon(
              entry.key,
              size: 22.sp,
              color: theme.colorScheme.onSurface,
            ),
          ),
        );
      },
    );
  }
}
