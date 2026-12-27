import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_mark.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';

final versionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  static const _documents = [
    ('Privacy policy', 'privacy'),
    ('Terms of use', 'terms'),
    ('Notices', 'notices'),
    ('Licences', 'licences'),
    ('Contact', 'contact'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) => RsPage(
    tools: backTool(context, name: 'Back to More'),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RsHead(
              'About',
              line:
                  'Resow is unofficial. It is not made or approved by '
                  'Jehovah’s Witnesses.',
            ),
            const SizedBox(height: Space.s20),
            for (final (label, name) in _documents)
              RsSettingRow(
                label: label,
                value: '',
                onTap: () => context.push(Routes.document(name)),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: MergeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: Space.s16,
                  children: [
                    const RsText('Version'),
                    RsText(
                      ref.watch(versionProvider).value ?? '',
                      tone: Tone.soft,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
    bottom: const RsMark(size: 40),
  );
}
