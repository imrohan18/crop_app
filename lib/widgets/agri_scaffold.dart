import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design/agri_palette.dart';
import '../design/agri_motion.dart';
import '../providers/motion_provider.dart';

class AgriScaffold extends StatefulWidget {
  final String? title;
  final List<Widget>? actions;
  final Widget body;
  final Widget? floatingActionButton;
  final bool showBack;

  const AgriScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.showBack = true,
  });

  @override
  State<AgriScaffold> createState() => _AgriScaffoldState();
}

class _AgriScaffoldState extends State<AgriScaffold> with SingleTickerProviderStateMixin {
  late final AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 14))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: widget.floatingActionButton,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              final t = reduced ? 0.15 : Curves.easeInOut.transform(_bgController.value);
              return Container(
                decoration: BoxDecoration(
                  gradient: AgriPalette.backgroundGradient(dark: dark, t: t),
                ),
              );
            },
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  floating: true,
                  snap: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  centerTitle: true,
                  leading: widget.showBack
                      ? IconButton(
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => Navigator.of(context).maybePop(),
                        )
                      : null,
                  title: widget.title == null ? null : Text(widget.title!),
                  actions: widget.actions,
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  sliver: SliverToBoxAdapter(child: widget.body),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
