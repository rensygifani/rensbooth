// lib/view/pages/frame_picker_page.dart
part of 'pages.dart';

class FramePickerPage extends StatefulWidget {
  const FramePickerPage({super.key});

  @override
  State<FramePickerPage> createState() => _FramePickerPageState();
}

class _FramePickerPageState extends State<FramePickerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FrameViewModel>().getAllFrames();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Const.colorBackground,
      appBar: AppBar(
        title: const Text('Pilih Frame'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.pop(),
        ),
      ),
      body: Consumer<FrameViewModel>(
        builder: (context, frameVM, child) {
          return Column(
            children: [
              _buildCategoryChips(frameVM),
              Expanded(child: _buildBody(context, frameVM)),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<FrameViewModel>(
        builder: (context, frameVM, child) {
          return _buildBottomAction(context, frameVM);
        },
      ),
    );
  }

  Widget _buildCategoryChips(FrameViewModel frameVM) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: Const.frameCategories.map((cat) {
            final isSelected = frameVM.selectedCategory == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (_) => frameVM.filterByCategory(cat),
                selectedColor: Const.colorPrimary,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Const.colorTextDark,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
                backgroundColor: const Color(0xFFF5F5F5),
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, FrameViewModel frameVM) {
    // Gunakan frameList (sesuai FrameViewModel asli)
    switch (frameVM.frameList.status) {
      case Status.loading:
      case Status.notStarted:
        return const LoadingWidget(message: 'Memuat frame...');
      case Status.error:
        return AppErrorWidget(
          message: frameVM.frameList.message ?? 'Gagal memuat frame',
          onRetry: () => frameVM.getAllFrames(),
        );
      case Status.completed:
        final frames = frameVM.frameList.data ?? [];
        if (frames.isEmpty) {
          return const Center(
            child: Text('Tidak ada frame tersedia',
                style: TextStyle(color: Const.colorTextGrey)),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemCount: frames.length,
          itemBuilder: (context, index) {
            final frame = frames[index];
            return FrameCardWidget(
              frame: frame,
              isSelected:
                  frameVM.selectedFrame?.frameId == frame.frameId,
              onTap: () => frameVM.selectFrame(frame),
            );
          },
        );
      default:
        return const LoadingWidget();
    }
  }

  Widget _buildBottomAction(BuildContext context, FrameViewModel frameVM) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      height: frameVM.hasSelectedFrame ? null : 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, -4),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (frameVM.selectedFrame != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: Const.colorPrimary, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Dipilih: ${frameVM.selectedFrame!.name}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Const.colorPrimary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Preview',
                      icon: Icons.visibility,
                      isOutlined: true,
                      onPressed: frameVM.selectedFrame == null
                          ? null
                          : () => context.push(Const.routePreview, extra: {
                                'frameName':
                                    frameVM.selectedFrame!.name,
                                'frameCategory':
                                    frameVM.selectedFrame!.category,
                                'frameEmoji':
                                    frameVM.selectedFrame!.emoji,
                                'isCustom': false,
                              }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: 'Mulai Foto',
                      icon: Icons.camera_alt,
                      onPressed: frameVM.selectedFrame == null
                          ? null
                          : () => context.push(Const.routeCamera),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
