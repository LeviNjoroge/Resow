import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routing/routes.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_toast.dart';
import 'document_text.dart';
import 'policy.dart';

/// The names in `Routes.document`, and the files in assets/legal/.
const _files = {
  'privacy': 'privacy-policy.md',
  'terms': 'terms-of-use.md',
  'notices': 'notices.md',
  'saved-details': 'if-someone-saved-your-details.md',
};

/// Opens a web address outside the app. False when nothing could open it.
final openAddressProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (address) => launchUrl(address, mode: LaunchMode.externalApplication),
);

final _documentProvider = FutureProvider.autoDispose
    .family<List<TextBlock>, String>((ref, name) async {
      Future<List<TextBlock>> read(String name) async => readMarkdown(
        await rootBundle.loadString('assets/legal/${_files[name]}'),
      );
      if (name != 'contact') return read(name);
      // The address is written once, at the end of the privacy policy.
      final policy = await read('privacy');
      final start = policy.lastIndexWhere(
        (b) => b.kind == BlockKind.heading && b.text == 'Contact',
      );
      return [
        const TextBlock(BlockKind.title, 'Contact'),
        ...policy.skip(start + 1),
      ];
    });

/// The privacy policy, the terms and the notices, word for word and offline.
class DocumentPage extends ConsumerWidget {
  const DocumentPage({super.key, required this.name});

  final String name;

  Future<void> _open(BuildContext context, WidgetRef ref, String link) async {
    for (final MapEntry(key: name, value: file) in _files.entries) {
      if (link == file) {
        await context.push(Routes.document(name));
        return;
      }
    }
    final toasts = ref.read(toastProvider.notifier);
    final address = Uri.parse(link);
    var opened = false;
    try {
      opened =
          address.isScheme('https') &&
          await ref.read(openAddressProvider)(address);
    } on Object {
      // Said below.
    }
    if (!opened) {
      toasts.show(
        const Toast('This link did not open', place: ToastPlace.page),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (name == 'licences') return const _Licences();
    final known = name == 'contact' || _files.containsKey(name);
    final blocks = known ? ref.watch(_documentProvider(name)) : null;
    // Whoever reads the policy here needs no notice of it. Behind the lock
    // nobody reads.
    if (name == 'privacy' &&
        blocks!.hasValue &&
        TickerMode.valuesOf(context).enabled) {
      ref.read(policySeenProvider).finish();
    }
    return RsPage(
      tools: backTool(context),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        if (!known || blocks!.hasError)
          const SliverToBoxAdapter(
            child: RsHead(
              'This page did not open',
              line: 'Go back, then try again.',
            ),
          )
        else if (blocks.value case final blocks?)
          SliverList.builder(
            itemCount: blocks.length,
            itemBuilder: (context, i) => BlockView(
              blocks[i],
              onLink: (link) => _open(context, ref, link),
            ),
          ),
      ],
    );
  }
}

/// The licence texts, by package. The fonts and icons come first.
final licencesProvider =
    FutureProvider.autoDispose<List<({String name, List<String> texts})>>((
      ref,
    ) async {
      const ours = {
        ...fontLicences,
        'Lucide icons': 'Lucide-LICENSE',
        'SQLite3 Multiple Ciphers': 'SQLite3MultipleCiphers',
      };
      final packages = <String, List<String>>{};
      await for (final entry in LicenseRegistry.licenses) {
        final text = entry.paragraphs.map((p) => p.text).join('\n\n');
        for (final package in entry.packages) {
          packages.putIfAbsent(package, () => []).add(text);
        }
      }
      final names = packages.keys.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      return [
        for (final MapEntry(key: name, value: file) in ours.entries)
          (
            name: name,
            texts: [await rootBundle.loadString('assets/licences/$file.txt')],
          ),
        for (final name in names) (name: name, texts: packages[name]!),
      ];
    });

class _Licences extends ConsumerWidget {
  const _Licences();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final licences = ref.watch(licencesProvider).value ?? const [];
    return RsPage(
      tools: backTool(context),
      slivers: [
        const SliverToBoxAdapter(child: RsHead('Licences')),
        const SliverPadding(padding: EdgeInsets.only(top: Space.s20)),
        SliverList.builder(
          itemCount: licences.length,
          itemBuilder: (context, i) => RsSettingRow(
            label: licences[i].name,
            value: '',
            onTap: () => Navigator.of(context).push(
              risingRoute<void>(context, (context) => _Licence(licences[i])),
            ),
          ),
        ),
      ],
    );
  }
}

class _Licence extends StatelessWidget {
  const _Licence(this.licence);

  final ({String name, List<String> texts}) licence;

  @override
  Widget build(BuildContext context) {
    final parts = licence.texts
        .expand((text) => text.split(RegExp(r'\n\s*\n')))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return RsPage(
      tools: backTool(context, onTap: () => Navigator.of(context).pop()),
      slivers: [
        SliverToBoxAdapter(child: RsHead(licence.name)),
        SliverList.builder(
          itemCount: parts.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(top: Space.s12),
            child: RsText(parts[i]),
          ),
        ),
      ],
    );
  }
}
