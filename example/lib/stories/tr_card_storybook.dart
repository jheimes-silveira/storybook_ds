// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';

const _trCardBuildersAll = <String>['', 'raw'];
const _trCardDefaultOnly = <String>[''];

/// Story do componente [TrCard] da biblioteca `trama_ui`.
class TrCardStorybook extends StatefulWidget {
  const TrCardStorybook({super.key});

  @override
  Storybook<TrCardStorybook> createState() => _TrCardStorybookState();
}

class _TrCardStorybookState extends Storybook<TrCardStorybook>
    with ShowroomStorybookThemeMixin<TrCardStorybook> {
  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  late final List<AttributeModel> attributes = [
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'title',
      selectedValue: 'Resumo da conta',
      required: true,
      builders: _trCardDefaultOnly,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'subtitle',
      selectedValue: 'Saldo atualizado e movimentações recentes',
      canBeNull: true,
      builders: _trCardDefaultOnly,
    ),
    AttributeModel.rangeDoubleInterval(
      name: 'elevation',
      begin: 0,
      end: 8,
      canBeNull: true,
      selectedValue: null,
      builders: _trCardBuildersAll,
    ),
    AttributeModel(
      name: 'onTap',
      type: 'Function()?',
      selectedValue: VariableOption(value: '(){}'),
      builders: _trCardBuildersAll,
    ),
  ];

  @override
  String get description =>
      'Contêiner de superfície da trama_ui que agrupa título, subtítulo, conteúdo e ação de toque opcional.';

  @override
  String get nameObjectInDisplay => 'TrCard';

  @override
  String get title => 'TrCard';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom => null;

  TrCard _buildDefaultCard() {
    final titleText = _knob<String>('title') ?? '';
    final subtitleText = _knob<String>('subtitle');
    final elevation = _knob<double>('elevation');
    final onTap = _knob<dynamic>('onTap') != null ? () {} : null;

    return TrCard(
      title: Text(titleText),
      subtitle: (subtitleText != null && subtitleText.isNotEmpty)
          ? Text(subtitleText)
          : null,
      elevation: elevation,
      onTap: onTap,
    );
  }

  TrCard _buildRawCard() {
    final elevation = _knob<double>('elevation');
    final onTap = _knob<dynamic>('onTap') != null ? () {} : null;

    return TrCard.raw(
      elevation: elevation,
      onTap: onTap,
      child: const Text('Conteúdo livre em TrCard.raw'),
    );
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: selectedConstructor == 'raw'
                ? _buildRawCard()
                : _buildDefaultCard(),
          ),
        ),
      ),
    );
  }
}
