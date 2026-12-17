import 'package:material_ui/material_ui.dart';

class DimScrim extends StatelessWidget {
  const DimScrim({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox.expand(
        child: ColoredBox(color: Color(0x99000000)),
      ),
    );
  }
}
