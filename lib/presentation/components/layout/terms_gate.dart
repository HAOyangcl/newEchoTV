import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/config_service.dart';
import '../../../services/subscription_service.dart';
import '../../../widgets/edit_dialog.dart';
import '../../../widgets/zen_ui.dart';

/// 协议拦截门禁组件
class TermsGate extends ConsumerStatefulWidget {
  final Widget child;
  const TermsGate({super.key, required this.child});

  @override
  ConsumerState<TermsGate> createState() => _TermsGateState();
}

class _TermsGateState extends ConsumerState<TermsGate> {
  bool _hasAgreed = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkTerms();
  }

  Future<void> _checkTerms() async {
    final agreed = await ref.read(configServiceProvider).getHasAgreedTerms();
    if (mounted) {
      setState(() {
        _hasAgreed = agreed;
        _isChecking = false;
      });
      if (agreed) {
        ref.read(subscriptionServiceProvider).checkAndRefreshAutoUpdateSubscriptions();
      }
    }
  }

  void _onAgree() async {
    await ref.read(configServiceProvider).setHasAgreedTerms(true);
    if (mounted) {
      setState(() => _hasAgreed = true);
      ref.read(subscriptionServiceProvider).checkAndRefreshAutoUpdateSubscriptions();
    }
  }

  Widget _buildTermsOverlay(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: Center(
        child: EditDialog(
          title: const Text('用户条款'),
          width: 460,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '欢迎使用 EchoTV。在您开始之前，请务必阅读并理解以下条款：',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 16),
              _buildTermsItem('1. 工具性质', 'EchoTV 仅作为一个本地/远程资源管理工具，不内置、不提供、不分发任何影视或直播内容。'),
              _buildTermsItem('2. 数据来源', '应用内展示的所有资源均由用户自行配置，用户需对所配置资源的合法性承担全部法律责任。'),
              _buildTermsItem('3. 隐私声明', '我们不会收集您的个人隐私数据，您的配置信息仅存储在您的设备本地或您指定的云端。'),
              const SizedBox(height: 16),
              Text(
                '点击"同意"即代表您已阅读并同意上述条款。若您不同意，请选择"退出应用"。',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.secondary),
              ),
            ],
          ),
          actions: [
            ZenButton(
              onPressed: () => exit(0),
              backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
              foregroundColor: Theme.of(context).colorScheme.secondary,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              height: 44,
              borderRadius: 16,
              child: const Text('退出应用', style: TextStyle(fontSize: 14)),
            ),
            const SizedBox(width: 8),
            ZenButton(
              onPressed: _onAgree,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              height: 44,
              borderRadius: 16,
              child: const Text('同意并继续', style: TextStyle(fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsItem(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return Container(color: Theme.of(context).scaffoldBackgroundColor);
    }

    return Stack(
      children: [
        widget.child,
        if (!_hasAgreed) _buildTermsOverlay(context),
      ],
    );
  }
}
