import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/widget/hearme_art.dart';
import '../logic/onboarding_logic.dart';

typedef _Slide = ({String image, String alt, String title, String body, double imageHeight, bool ring});

const List<_Slide> _slides = <_Slide>[
  (
    image: 'assets/images/onboarding_1.png',
    alt: 'Цэнхэр болон нил ягаан ярианы бөмбөлөг дүрүүд ярилцаж байна',
    title: 'Тусламж хүсэх, гомдол гаргах',
    body: 'Сургууль дээр тулгарсан асуудлаа бичиж, тусламж хүсэх эсвэл гомдол гаргах боломжтой.',
    imageHeight: 190,
    ring: false,
  ),
  (
    image: 'assets/images/onboarding_2.png',
    alt: 'Дохионы цагиргаар хүрээлэгдсэн улаан хамгаалалтын бамбай',
    title: 'Яаралтай тусламж',
    body: 'Яаралтай үед улаан товчийг 5 секунд дарж барихад сургуульд тань дохио очно.',
    imageHeight: 210,
    ring: true,
  ),
  (
    image: 'assets/images/onboarding_3.png',
    alt: 'Ном, видео болон байршлын дүрсээр хүрээлэгдсэн ярианы бөмбөлөг дүр',
    title: 'Зөвлөгөө ба боломжууд',
    body: 'Зөвлөгөө уншиж, дасгал хийж, очих газар болон хөтөлбөрүүдтэй танилцаарай.',
    imageHeight: 205,
    ring: false,
  ),
];

const Color _ink = Color(0xFF0B1736);
const Color _blue = Color(0xFF0955E2);
const Color _sheet = Color(0xFFFAFBFD);

class OnboardingView extends GetView<OnboardingLogic> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFCEE9FF), Color(0xFFDDE9FF), Color(0xFFE6DCFF)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Obx(() {
            final int index = controller.state.index.value;
            return Column(
              children: <Widget>[
                _TopBar(index: index),
                _Dots(index: index),
                Expanded(
                  child: PageView.builder(
                    controller: controller.pages,
                    itemCount: _slides.length,
                    onPageChanged: controller.onPageChanged,
                    itemBuilder: (_, int i) => _SlidePage(slide: _slides[i]),
                  ),
                ),
                Container(
                  color: _sheet,
                  padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: controller.next,
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(controller.isLast ? (controller.isReplay ? 'Буцах' : 'Эхлэх') : 'Дараах'),
                          if (!controller.isLast) ...<Widget>[
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _TopBar extends GetView<OnboardingLogic> {
  const _TopBar({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: index == 0
                  ? const SizedBox(width: 48, height: 48)
                  : IconButton(
                      onPressed: controller.previous,
                      tooltip: 'Өмнөх слайд',
                      color: _ink,
                      style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.7)),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
            ),
          ),
          const BrandLogo(size: 38, background: _blue),
          const SizedBox(width: 8),
          const Text(
            'HeyBro!',
            style: TextStyle(color: _ink, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -0.6),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: controller.finish,
                style: TextButton.styleFrom(foregroundColor: _blue, minimumSize: const Size(48, 48)),
                child: const Text('Алгасах', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends GetView<OnboardingLogic> {
  const _Dots({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < _slides.length; i++)
          Semantics(
            button: true,
            selected: i == index,
            label: '${i + 1}-р слайд: ${_slides[i].title}',
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => controller.goTo(i),
              radius: 20,
              child: SizedBox(
                width: 36,
                height: 44,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: i == index ? 28 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: i == index ? _blue : _blue.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SlidePage extends StatelessWidget {
  const _SlidePage({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          flex: 11,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (slide.ring)
                  Container(
                    width: 224,
                    height: 224,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[Color(0x24EF4444), Color(0x00EF4444)],
                        stops: <double>[0, 0.72],
                      ),
                    ),
                  ),
                Image.asset(slide.image, height: slide.imageHeight, semanticLabel: slide.alt),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 9,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
            decoration: const BoxDecoration(
              color: _sheet,
              borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    slide.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _ink, fontSize: 24, fontWeight: FontWeight.w800, height: 1.25),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF526584),
                    fontSize: 15,
                    height: 1.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
