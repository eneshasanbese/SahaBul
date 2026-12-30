import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/slot_hold.dart';
import '../../providers/payment_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/bars/selection_bar.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/pinned_top.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/text_link.dart';
import 'payment_form.dart';
import 'test_cards_sheet.dart';

/// Ekran 10: Ödeme.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen(this.hold, {super.key});

  final SlotHold hold;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  /// Klavye açıkken bir alana ve hata yazısına yetecek yükseklik.
  static const _minFormHeight = 120.0;

  late final PaymentProvider _payment;
  final _inputs = PaymentInputs();
  final _anchors = FormAnchors(PaymentProvider.fields);
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    _payment = PaymentProvider(BookingRepository(context.read<ApiClient>()), widget.hold)
      ..addListener(_closeSheet);
  }

  @override
  void dispose() {
    _payment.dispose();
    _inputs.dispose();
    super.dispose();
  }

  /// Form kalkınca üstündeki pencere de kapanır. Saati bırakan pencere, cevap gelince
  /// kendisi kapanır; burada da kapatılırsa Ödeme kapanırdı.
  void _closeSheet() {
    if (!_sheetOpen || _payment.step == PaymentStep.form || _payment.releasing) return;
    _sheetOpen = false;
    Navigator.of(context, rootNavigator: true).pop();
  }

  Future<T> _openSheet<T>(Future<T> Function() open) async {
    FocusManager.instance.primaryFocus?.unfocus();
    _sheetOpen = true;
    final result = await open();
    _sheetOpen = false;
    return result;
  }

  Future<void> _showTestCards() async {
    if (_payment.paying) return;
    final number = await _openSheet(() => showTestCardsSheet(context));
    if (number == null || !mounted) return;
    _inputs.number.text = number;
    _payment.errors.clear('cardNumber');
  }

  Future<void> _leave() async {
    if (_payment.step != PaymentStep.form || _payment.paying) return;
    final left = await _openSheet(
      () => showConfirmSheet(
        context,
        'Ödemeden çıkılsın mı?',
        'Saati senin için 5 dakikalığına ayırdık. Çıkarsan saat hemen boşalır ve başkası alabilir.',
        'Saati bırak',
        'Ödemeye devam et',
        () async {
          await _payment.release();
          return true;
        },
      ),
    );
    if (left && mounted && _payment.step == PaymentStep.form) context.pop();
  }

  Future<void> _pay() async {
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _showProblem(await _payment.pay(_inputs.card));
  }

  Future<void> _askAgain() async => _showProblem(await _payment.askAgain());

  void _showProblem(PaymentProblem? problem) {
    if (!mounted) return;
    switch (problem) {
      case PaymentProblem.fields:
        _anchors.showFirst(_payment.errors);
      case PaymentProblem.acceptance:
        _anchors.show(PaymentProvider.acceptanceField);
      case PaymentProblem.notTaken:
        AppStrip.error(context, const ServerError(), text: 'Ödeme alınmadı.', onRetry: _pay);
      case null:
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _payment,
    builder: (_, _) => PopScope(
      canPop: _payment.step == PaymentStep.expired,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: _payment.step == PaymentStep.form ? _form() : _result(),
    ),
  );

  Widget _form() => Scaffold(
    body: PinnedTop(
      minHeight: _minFormHeight,
      top: [
        _header(_payment.paying ? HeaderBack.passive : HeaderBack.normal),
        ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PaymentForm.side, 16, PaymentForm.side, 0),
            child: InfoBox(
              '**Test ortamıdır, gerçek kart girmeyin.**',
              icon: LucideIcons.triangleAlert,
              link: TextLink('Test kartları', _showTestCards),
            ),
          ),
        ),
      ],
      child: PaymentForm(_payment, _inputs, _anchors),
    ),
    bottomNavigationBar: SelectionBar(
      _TimeLeft(_payment),
      Formats.money(widget.hold.price),
      PrimaryButton('Öde', _pay, busy: _payment.paying),
    ),
  );

  Widget _result() => Scaffold(
    body: Column(
      children: [
        _header(_payment.step == PaymentStep.expired ? HeaderBack.normal : HeaderBack.none),
        Expanded(child: _status()),
      ],
    ),
  );

  Widget _header(HeaderBack back) => InnerHeader('Ödeme', back: back);

  Widget _status() => switch (_payment.step) {
    PaymentStep.form || PaymentStep.asking => const StatusView.waiting(
      'Ödemenin sonucunu soruyoruz',
      'Bağlantı koptu. Bağlantı gelince sonucu öğreneceğiz…',
    ),
    PaymentStep.unknown => StatusView(
      LucideIcons.wifiOff,
      'Ödemenin sonucu öğrenilemedi',
      'İnternetini kontrol edip yeniden sor.',
      button: PrimaryButton('Yeniden sor', _askAgain),
    ),
    PaymentStep.expired => StatusView(
      LucideIcons.timerOff,
      'Süre doldu',
      'Ayırdığın saat boşaldı. Hâlâ boşsa yeniden seçebilirsin.',
      button: PrimaryButton('Saha sayfasına dön', context.pop),
    ),
    PaymentStep.paid => _paid(),
  };

  Widget _paid() {
    final hold = widget.hold;
    final start = Formats.turkey(hold.startsAt);
    return StatusView(
      LucideIcons.check,
      'Rezervasyonun kesinleşti',
      '${hold.businessName} · ${hold.pitchName}\n'
          '${Formats.dayDate(start)}, ${Formats.hourRange(start.hour)}',
      button: PrimaryButton(
        'Rezervasyonu gör',
        () => context.pushReplacement(AppRoutes.booking(hold.id)),
      ),
      link: TextLink('Sahalara dön', () => context.go(AppRoutes.pitches)),
    );
  }
}

/// Seçim çubuğundaki geri sayım; her saniye yalnız süre yeniden çizilir.
class _TimeLeft extends StatelessWidget {
  const _TimeLeft(this.payment);

  final PaymentProvider payment;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Icon(LucideIcons.timer, size: 16, color: context.colors.textMuted),
      Flexible(
        child: ListenableBuilder(
          listenable: payment.countdown,
          builder: (context, _) => Text.rich(
            TextSpan(
              text: 'Kalan süre ',
              children: [
                TextSpan(
                  text: payment.countdown.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

/// Ödeme adresi ayırma bilgisi olmadan açıldı; Saha arama'ya geçer.
///
/// Ayırma sonradan okunamaz: uygulama Ödeme'deyken kapatıldıysa da böyle olur.
class PaymentLost extends StatefulWidget {
  const PaymentLost({super.key});

  @override
  State<PaymentLost> createState() => _PaymentLostState();
}

class _PaymentLostState extends State<PaymentLost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRoutes.pitches);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
