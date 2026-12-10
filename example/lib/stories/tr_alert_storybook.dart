// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';

const _trAlertBuildersAll = <String>['', 'success', 'warning', 'destructive'];
const _trAlertDefaultOnly = <String>[''];

/// Story do componente [TrAlert] da biblioteca `trama_ui`.
class TrAlertStorybook extends StatefulWidget {
  const TrAlertStorybook({super.key});

  @override
  Storybook<TrAlertStorybook> createState() => _TrAlertStorybookState();
}

class _TrAlertStorybookState extends Storybook<TrAlertStorybook>
    with ShowroomStorybookThemeMixin<TrAlertStorybook> {
  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  late final List<AttributeModel> attributes = [
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'title',
      selectedValue: 'Atualização disponível',
      required: true,
      builders: _trAlertBuildersAll,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'subtitle',
      selectedValue: 'Uma nova versão está pronta para instalação.',
      canBeNull: true,
      builders: _trAlertBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'variant',
      selectedValue: TrAlertVariant.default_,
      values: TrAlertVariant.values,
      builders: _trAlertDefaultOnly,
    ),
  ];

  @override
  String get description =>
      'Banner de feedback contextual da trama_ui com variantes semânticas e suporte a acessibilidade.';

  @override
  String get nameObjectInDisplay => 'TrAlert';

  @override
  String get title => 'TrAlert';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom => null;

  TrAlert _buildAlert() {
    final titleText = _knob<String>('title') ?? '';
    final subtitleText = _knob<String>('subtitle');
    final subtitleWidget = (subtitleText != null && subtitleText.isNotEmpty)
        ? Text(subtitleText)
        : null;

    switch (selectedConstructor) {
      case 'success':
        return TrAlert.success(
          title: Text(titleText),
          subtitle: subtitleWidget,
        );
      case 'warning':
        return TrAlert.warning(
          title: Text(titleText),
          subtitle: subtitleWidget,
        );
      case 'destructive':
        return TrAlert.destructive(
          title: Text(titleText),
          subtitle: subtitleWidget,
        );
      default:
        return TrAlert(
          title: Text(titleText),
          subtitle: subtitleWidget,
          variant: _knob<TrAlertVariant>('variant') ?? TrAlertVariant.default_,
        );
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _buildAlert(),
          ),
        ),
      ),
    );
  }
}
