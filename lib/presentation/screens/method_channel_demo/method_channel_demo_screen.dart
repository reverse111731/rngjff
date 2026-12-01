import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'web_device_info_stub.dart'
    if (dart.library.js_interop) 'web_device_info.dart' as web_device_info;

const MethodChannel _deviceInfoChannel =
    MethodChannel('com.bco.random_name/device_info');

class MethodChannelDemoScreen extends StatefulWidget {
  const MethodChannelDemoScreen({super.key});

  @override
  State<MethodChannelDemoScreen> createState() =>
      _MethodChannelDemoScreenState();
}

class _MethodChannelDemoScreenState extends State<MethodChannelDemoScreen> {
  bool _useMethodChannel = false;
  bool _isLoading = false;
  String? _result;
  bool _resultIsError = false;

  String _getDartDeviceInfo() {
    return 'Dart function ran at ${DateTime.now().toIso8601String()}';
  }

  Future<void> _runSelectedMethod() async {
    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final result = _useMethodChannel
          ? await _getPlatformDeviceInfo()
          : _getDartDeviceInfo();
      if (!mounted) return;
      setState(() {
        _result = result;
        _resultIsError = false;
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _result = 'No platform implementation is registered for this target.';
        _resultIsError = true;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _result = 'Native call failed: ${error.message ?? error.code}';
        _resultIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<String> _getPlatformDeviceInfo() async {
    if (kIsWeb) {
      return web_device_info.getWebDeviceInfo();
    }
    return _getNativeDeviceInfo();
  }

  Future<String> _getNativeDeviceInfo() async {
    final info = await _deviceInfoChannel
        .invokeMapMethod<String, String>('getDeviceInfo');
    if (info == null) {
      throw PlatformException(
        code: 'empty_response',
        message: 'The native method returned no device information.',
      );
    }
    return 'Native method channel: ${info['platform']} ${info['version']}';
  }

  @override
  Widget build(BuildContext context) {
    final methodDescription = _useMethodChannel
        ? (kIsWeb
            ? 'The button reads browser information.'
            : 'The button calls Android or iOS code via MethodChannel.')
        : 'The button calls a Dart function.';

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter and Native Methods')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Compare a Dart function with a platform-specific implementation.',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              title: const Text('Use platform-specific implementation'),
              subtitle: Text(methodDescription),
              value: _useMethodChannel,
              onChanged: _isLoading
                  ? null
                  : (value) => setState(() {
                        _useMethodChannel = value;
                        _result = null;
                      }),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isLoading ? null : _runSelectedMethod,
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            label: const Text('Run selected method'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            Semantics(
              liveRegion: true,
              child: Text(
                _result!,
                style: TextStyle(
                  color: _resultIsError
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.primary,
                  fontSize: 16,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Text(
            'Android and iOS use a MethodChannel to call native code. Web '
            'cannot run that Kotlin or Swift handler, so it reads the browser '
            'user agent instead. A Flutter plugin can package platform-specific '
            'implementations behind one reusable Dart API.',
          ),
        ],
      ),
    );
  }
}
