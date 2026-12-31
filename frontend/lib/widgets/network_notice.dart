import 'package:flutter/material.dart';

import 'network_stub.dart' if (dart.library.js_interop) 'network_browser.dart';

class NetworkNotice extends StatefulWidget {
  const NetworkNotice({
    super.key,
    required this.child,
    this.observe = observeOffline,
  });
  final Widget child;
  final VoidCallback Function(ValueChanged<bool>) observe;
  @override
  State<NetworkNotice> createState() => _NetworkNoticeState();
}

class _NetworkNoticeState extends State<NetworkNotice> {
  bool offline = false;
  late final VoidCallback stop;
  @override
  void initState() {
    super.initState();
    stop = widget.observe((value) {
      if (offline != value) setState(() => offline = value);
    });
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (offline)
        Semantics(
          liveRegion: true,
          child: Material(
            color: const Color(0xffffedc1),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      color: Color(0xff50350b),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Flexible(
                      child: Text(
                        'No internet connection. You can keep using loaded demo data. Some images may be unavailable.',
                        style: TextStyle(color: Color(0xff50350b)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      Expanded(child: widget.child),
    ],
  );
}
