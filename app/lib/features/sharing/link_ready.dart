import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import 'sharing.dart';

/// Hands a link to another app.
abstract interface class LinkSender {
  /// False when the reader changed their mind. Null when this device has no
  /// way to send, so that the link should be copied instead.
  Future<bool?> send(String address);
  Future<void> copy(String address);
}

final linkSenderProvider = Provider<LinkSender>(
  (ref) => const DeviceLinkSender(),
);

class DeviceLinkSender implements LinkSender {
  const DeviceLinkSender();

  @override
  Future<bool?> send(String address) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: address, mailToFallbackEnabled: false),
      );
      return switch (result.status) {
        ShareResultStatus.success => true,
        ShareResultStatus.dismissed => false,
        ShareResultStatus.unavailable => null,
      };
    } on Object {
      return null;
    }
  }

  @override
  Future<void> copy(String address) =>
      Clipboard.setData(ClipboardData(text: address));
}

/// The link, once it is made. It is shown nowhere else: leaving this page
/// forgets the key.
class LinkReady extends ConsumerStatefulWidget {
  const LinkReady(
    this.link, {
    super.key,
    this.cancel = 'Cancel share',
    this.sentMeans,
    this.onSent,
  });

  final MadeLink link;
  final String cancel;

  /// What changes here once the link is sent. Null when nothing does, and
  /// then the reader is not asked.
  final String? sentMeans;
  final Future<void> Function()? onSent;

  @override
  ConsumerState<LinkReady> createState() => _LinkReadyState();
}

class _LinkReadyState extends ConsumerState<LinkReady> {
  String? _problem;
  var _busy = false;

  Future<void> _send() async {
    final sender = ref.read(linkSenderProvider);
    switch (await sender.send(widget.link.address)) {
      case null:
        await _copy();
      case true when mounted:
        if (widget.sentMeans == null) return;
        await _ask();
      default:
    }
  }

  Future<void> _copy() async {
    await ref.read(linkSenderProvider).copy(widget.link.address);
    ref
        .read(toastProvider.notifier)
        .show(const Toast('Link copied', place: ToastPlace.page));
  }

  /// True when the reader has sent the link.
  Future<bool> _ask() async {
    final sent = await askFirst(
      context,
      title: 'Did you send the link?',
      body: widget.sentMeans,
      yes: 'Yes, sent',
      no: 'Not yet',
    );
    if (!sent || !mounted) return false;
    try {
      await widget.onSent!();
    } on Object {
      if (mounted) {
        setState(
          () => _problem = 'That could not be saved. Nothing has changed here.',
        );
      }
    }
    return true;
  }

  Future<void> _leave() async {
    if (_busy) return;
    if (widget.sentMeans != null && await _ask()) return;
    if (mounted) leave(context);
  }

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final (:address, :serverId, :manageToken) = widget.link;
    try {
      await ref.read(sharingProvider)!.cancel(serverId, manageToken);
      if (mounted) leave(context);
    } on Object {
      _problem =
          'The link could not be cancelled, so it still works. Try again when '
          'you’re connected.';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (gone, _) {
      if (!gone) unawaited(_leave());
    },
    child: RsPage(
      tools: backTool(context, name: 'Close', close: true, onTap: _leave),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RsHead(
                'Your link is ready',
                line:
                    'Works once, for seven days. Anyone with this link can '
                    'open it.',
              ),
              if (_problem != null) ...[
                const SizedBox(height: Space.s12),
                RsAlert(_problem!),
              ],
              const SizedBox(height: Space.s32),
              RsButton('Send', onTap: _send),
              const SizedBox(height: Space.s8),
              RsWordButton('Copy link', onTap: _copy),
              const SizedBox(height: Space.s4),
              RsWordButton(widget.cancel, onTap: _cancel),
            ],
          ),
        ),
      ],
    ),
  );
}
