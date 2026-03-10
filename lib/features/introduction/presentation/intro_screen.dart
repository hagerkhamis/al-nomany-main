import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:gyms/core/utils/assets.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:gyms/core/utils/gaps.dart';


import '../../../core/locale/app_localizations.dart';
import '../../../core/utils/constants.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  Widget getIntroPages(
      {required String imagePath,
      required String constText,
      required Size screenSize,
      required String title,
      required BuildContext context}) {
    return ZoomIn(
      child: Scaffold(
          //backgroundColor: kPrimaryColor,
          body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              kPrimaryColor,
              kPrimaryColor,
              kPrimaryColor,
            ],
            // begin: const FractionalOffset(0.0, 0.0),
            // end: const FractionalOffset(1.0, 0.0),
            // stops: const [0, 0.4560239911079407, 1],
            begin: const Alignment(-0.0, -0.68),
            end: const Alignment(0.0, 0.68),
          ),
        ),
        child: Column(
          children: [
            // ClipPath(
            //   clipper: RoundedClipper(),
            //   child: AnimatedContainer(
            //     duration: const Duration(seconds: 3),
            //     height: screenSize.height - 80,
            //     color: Colors.white,
            //   ),
            // ),
            Padding(
              padding: const EdgeInsets.only(top: 120),
              child: Image.asset(
                imagePath,
                //fit: BoxFit.cover,
                color: Colors.white
                ,
                alignment: Alignment.center,
                height: screenSize.height * .4,
                width: screenSize.width * .6,
              ),
            ),
            Column(
                //textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Gaps.vGap12,
                  SizedBox(
                    width: 200,
                    child: Text(
                      textAlign: TextAlign.center,
                      title,
                      style: const TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ),
                  Gaps.vGap15,
                  SizedBox(
                    width: screenSize.width - 25,
                    child: Text(
                      constText,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: const TextStyle(color: Colors.white, fontSize: 17),
                    ),
                  ),
                ])
          ],
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    // Use Localizations.of directly to avoid null check operator
    final AppLocalizations? localeNullable = Localizations.of<AppLocalizations>(context, AppLocalizations);
    // If locale is null, we'll use default Arabic text
    final String skipText = localeNullable?.translate('skip') ?? 'تخطي';
    List<Widget>? introPages = [];

    introPages.add(getIntroPages(
        imagePath: AssetsData.logo,
        constText: "تطبيق جيم النعماني يرحب بكم ويقدم لكم اسهل الخدمات",
        screenSize: screenSize,
        title: "جيم النعماني",
        context: context));

    introPages.add(getIntroPages(
        imagePath: AssetsData.logo,
        constText: "تتبع اشتراكك والاطلاع علي الاشتراكات الآخري",
        screenSize: screenSize,
        title: "جيم النعماني",
        context: context));

    introPages.add(getIntroPages(
        imagePath: AssetsData.logo,
        constText: "خدمه الباركود وادسال دعوة",
        screenSize: screenSize,
        title: "جيم النعماني",
        context: context));

    return IntroductionScreen(
        dotsDecorator: DotsDecorator(
            // spacing: EdgeInsets.only(left: 2, right: 3),
            color: Colors.white,
            size: Size(screenSize.width * .023, screenSize.height * .025),
            activeColor: kPrimaryColor),
        //  dotsContainerDecorator: BoxDecoration(color: Colors.red),
        //rtl: true,
        // resizeToAvoidBottomInset: true,
        next: Text(
          skipText,
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
        done: Text(
          skipText,
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
        // nextFlex: 1,
        // dotsFlex:3,
        doneStyle: TextButton.styleFrom(alignment: Alignment.bottomLeft),
        nextStyle: TextButton.styleFrom(alignment: Alignment.bottomLeft),
        onDone: () {
          Navigator.pushReplacementNamed(context, kLoginScreenRoute);
        },
        showDoneButton: true,
        rawPages: introPages
        // getIntroPages(
        //     constText: "تطبيقــــك المميـز لخدمـات الميديــــا",
        //     imagePath: "assets/images/intro1.png",
        //     screenSize: screenSize,
        //     title:
        //         "يمكنــــك الآن استخــدام تطبيقنـا المميـــز فى جميع خدمات الميديا متوفرون دائما لخدمتك",
        //     context: context),

        // getIntroPages(
        //     constText: "تطبيقــــك المميـز لخدمـات الميديــــا",
        //     imagePath: "assets/images/intro2.png",
        //     screenSize: screenSize,
        //     title:
        //         "يمكنــــك الآن استخــدام تطبيقنـا المميـــز فى جميع خدمات الميديا متوفرون دائما لخدمتك",
        //     context: context),
        // getIntroPages(
        //     constText: locale.translate('finger_print_system')!,
        //     imagePath: "assets/images/intro3.png",
        //     screenSize: screenSize,
        //     title: locale
        //         .translate('the_employee_can_view_his_accrued_leave_balance')!),

        );
  }
}
