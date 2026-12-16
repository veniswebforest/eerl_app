/// How wide an IEC Executive page's content may grow.
///
/// The screens were designed for phones. On a tablet the page uses the full
/// width standing up (portrait) and stops at [pageMaxWidth], centred, lying
/// down (landscape). Phones are narrower than the cap, so they look as
/// before. Every page reads its width from here, so the tablet look changes
/// in one place.
abstract final class IecLayout {
  static const double pageMaxWidth = 840;
}
