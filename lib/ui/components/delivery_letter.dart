import 'package:material_ui/material_ui.dart';

import '../../domain/setup/setup_state.dart';

class DeliveryLetter extends StatelessWidget {
  const DeliveryLetter({
    super.key,
    required this.originCity,
    this.destinationCity,
    this.onSelectDestination,
  });

  final City originCity;
  final City? destinationCity;
  final VoidCallback? onSelectDestination;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 104,
    height: 128,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Image.asset('assets/letters/letter-clear.png', width: 104, height: 128),
        Positioned(
          left: 15,
          top: 10,
          child: Image.asset(originCity.shieldAsset, width: 30, height: 28),
        ),
        Positioned(
          left: 60,
          top: 47,
          child: SizedBox(
            width: 38,
            height: 70,
            child: onSelectDestination == null
                ? destinationCity == null
                      ? const SizedBox.shrink()
                      : Image.asset(destinationCity!.miniBannerAsset)
                : TextButton(
                    key: const ValueKey('letter-banner'),
                    onPressed: onSelectDestination,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: destinationCity == null
                        ? const Text('?')
                        : Image.asset(destinationCity!.miniBannerAsset),
                  ),
          ),
        ),
      ],
    ),
  );
}
