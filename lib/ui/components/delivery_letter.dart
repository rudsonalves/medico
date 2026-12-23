import 'package:material_ui/material_ui.dart';

import '../../domain/setup/setup_state.dart';

class DeliveryLetter extends StatelessWidget {
  const DeliveryLetter({
    super.key,
    required this.originCity,
    required this.destinationCity,
  });

  final City originCity;
  final City destinationCity;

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
          child: Image.asset(
            destinationCity.miniBannerAsset,
            width: 38,
            height: 70,
          ),
        ),
      ],
    ),
  );
}
