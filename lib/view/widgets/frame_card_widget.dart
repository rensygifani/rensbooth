// lib/view/widgets/frame_card_widget.dart
part of 'widgets.dart';

class FrameCardWidget extends StatelessWidget {
  final FrameModel frame;
  final bool isSelected;
  final VoidCallback onTap;

  const FrameCardWidget({
    super.key,
    required this.frame,
    required this.isSelected,
    required this.onTap,
  });

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Minimalis':  return Colors.grey.shade400;
      case 'Vintage':    return Colors.brown.shade300;
      case 'Aesthetic':  return Colors.pink.shade200;
      case 'Birthday':   return Colors.orange.shade300;
      case 'Wedding':    return Colors.amber.shade300;
      case 'Graduation': return Colors.blue.shade300;
      case 'Party':      return Colors.purple.shade300;
      case 'Custom':     return Const.colorPrimary;
      default:           return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Const.animFast,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Const.radiusLarge),
          border: Border.all(
            color: isSelected ? Const.colorPrimary : Colors.grey.shade200,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(
                  color: Const.colorPrimary.withOpacity(0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4))]
              : [],
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: _categoryColor(frame.category), width: 3),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(frame.emoji,
                                  style: const TextStyle(fontSize: 36)),
                              const Icon(Icons.person,
                                  size: 28, color: Colors.black12),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 4, left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _categoryColor(frame.category)
                                  .withOpacity(0.85),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(frame.category,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                  child: Text(frame.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            if (isSelected)
              Positioned(
                top: 6, right: 6,
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(
                      color: Const.colorPrimary, shape: BoxShape.circle),
                  child: const Icon(Icons.check,
                      color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
