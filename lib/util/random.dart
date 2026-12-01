import 'package:stock_check/_lib.dart';

enum ToastType { success, error, warning }

class NotificationUtil {
  static void toast(String msg, {ToastType type = ToastType.success}) {
    showOverlayNotification((context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      IconData icon;
      Color bgColor;
      Color foregroundColor;

      switch (type) {
        case ToastType.success:
          icon = Icons.check_circle_rounded;
          bgColor = isDark ? Color(0xFFECFDF5) : const Color(0xFFECFDF5);
          foregroundColor = !isDark ? Colors.black : Colors.black;

          break;

        case ToastType.error:
          icon = Icons.cancel_rounded;
          bgColor = isDark ? Color(0xFFF26969) : const Color(0xFF932929);
          foregroundColor = !isDark ? Colors.white : Colors.black;

          break;

        case ToastType.warning:
          icon = Icons.warning_rounded;
          bgColor = isDark ? Color(0xFFF7B13C) : const Color(0xFF935F07);
          foregroundColor = !isDark ? Colors.white : Colors.black;

          break;
      }

      return SafeArea(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.only(left: 16, right: 16, top: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),

            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(icon, size: 24, color: foregroundColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    msg,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foregroundColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }, duration: const Duration(seconds: 3));
  }
}
