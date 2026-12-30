import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/business.dart';
import '../../providers/business_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/business_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/status_card.dart';
import '../../widgets/cards/status_tag.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/form_skeleton.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/main_header.dart';
import '../../widgets/text/section_title.dart';
import 'business_form.dart';

/// Ekran 16: İşletmem.
class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key, required this.approved});

  /// Onaylı sahibin Hesabım'dan açtığı ekran; değilse alt menüdeki başvuru ekranı.
  final bool approved;

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  late final _business = BusinessProvider(
    BusinessRepository(context.read<ApiClient>()),
    context.read<SessionProvider>(),
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _business.load();
    // Başvuru sonucunun bildirimine dokunan kişi ekranın eski hâlini görmesin.
    _lifecycle = AppLifecycleListener(onResume: _business.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _business.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _business.refresh,
    child: Scaffold(
      body: Column(
        children: [
          widget.approved ? const InnerHeader('İşletmem') : const MainHeader('İşletmem'),
          Expanded(
            child: StateBuilder(
              _business,
              const FormSkeleton(),
              const SizedBox.shrink(),
              (_, business) => _content(business),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _content(Business business) => switch (business.status) {
    // Oturum onayı işleyince Takvim açılır; o ana kadar form görünmez.
    BusinessStatus.approved when !widget.approved => const FormSkeleton(),
    BusinessStatus.pending => _PendingApplication(business.info),
    // Durum değişince form baştan kurulur.
    final status => BusinessForm(_business, business, key: ValueKey(status)),
  };
}

/// İncelenen, değiştirilemeyen başvuru.
class _PendingApplication extends StatelessWidget {
  const _PendingApplication(this.info);

  final BusinessInfo info;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.listBackground,
    child: FormBody([
      const StatusCard(
        StatusTag('İnceleniyor', StatusTone.neutral),
        'Başvurun yöneticinin kararını bekliyor. Sonuç bildirimle gelir.',
      ),
      const SectionTitle('Başvurun'),
      InfoCard([
        InfoItem('İşletme adı', info.name),
        InfoItem('Telefon', Formats.phone(info.phone)),
        InfoItem('İl / ilçe', '${info.province?.name} / ${info.district?.name}'),
        InfoItem('Açık adres', info.address),
        InfoItem('Vergi numarası', info.taxNumber),
      ]),
    ]),
  );
}
