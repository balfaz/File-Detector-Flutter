import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class TrayService with TrayListener {
  bool _initialized = false;
  void Function()? _onShow;
  void Function()? _onExit;
  void Function()? _onRescan;

  Future<void> initialize({
    required void Function() onShow,
    required void Function() onExit,
    required void Function() onRescan,
  }) async {
    _onShow = onShow;
    _onExit = onExit;
    _onRescan = onRescan;

    trayManager.addListener(this);

    await trayManager.setIcon('assets/logo.ico');

    final menu = Menu(
      items: [
        MenuItem(key: 'open', label: 'Apri'),
        MenuItem.separator(),
        MenuItem(key: 'rescan', label: 'Rescan ordini'),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: 'Ferma e chiudi'),
      ],
    );

    await trayManager.setContextMenu(menu);

    _initialized = true;
  }

  Future<void> updateTooltip(String text) async {
    if (!_initialized) return;
    try {
      await trayManager.setToolTip(text);
    } catch (_) {}
  }

  Future<void> showWindow() async {
    await windowManager.setSkipTaskbar(false);
    await windowManager.show();
    await windowManager.focus();
    _onShow?.call();
  }

  @override
  void onTrayIconMouseDown() {
    showWindow();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == 'open') {
      showWindow();
    } else if (menuItem.key == 'rescan') {
      _onRescan?.call();
    } else if (menuItem.key == 'exit') {
      _onExit?.call();
    }
  }
}
