# Referência Técnica do `storybook_ds`

Guia compacto da API pública do pacote `storybook_ds` para uso independente em
qualquer projeto Flutter.

## Estrutura base de uma Story

Toda story é um `StatefulWidget` cujo `State` estende `Storybook<T>`:

```dart
class MeuComponenteStorybook extends StatefulWidget {
  const MeuComponenteStorybook({super.key});

  @override
  Storybook<MeuComponenteStorybook> createState() =>
      _MeuComponenteStorybookState();
}

class _MeuComponenteStorybookState extends Storybook<MeuComponenteStorybook> {
  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  String get title => 'MeuComponente';

  @override
  String get nameObjectInDisplay => 'MeuComponente';

  @override
  String get description => 'Descrição objetiva do componente e seu uso.';

  @override
  late final List<AttributeModel> attributes = [...];

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      _buildExtraConfig;

  @override
  Widget buildComponentWidget(BuildContext context) { ... }
}
```

### Propriedades e métodos principais de `Storybook<T>`

| Membro | Papel |
| :--- | :--- |
| `title` | Título exibido no painel de atributos. |
| `description` | Resumo exibido abaixo do título no painel lateral. |
| `nameObjectInDisplay` | Nome da classe usado no gerador de snippet de código (`updatePreviewCode`). |
| `attributes` | Lista de `AttributeModel` editáveis (knobs). |
| `selectedConstructor` | Getter/setter do construtor ativo (`''` = padrão; `'outline'` = `.outline()`). |
| `getWhereAttribut(name)` | Lê o valor atual (`selectedValue?.value`) de um atributo pelo `name`. |
| `extraAttributesConfigCustom` | Callback `Widget Function(BuildContext)` renderizado no painel lateral, logo abaixo do seletor de construtores e acima dos atributos. **Não entra no snippet gerado** — ideal para *Cenários prontos* e controles de simulação. |
| `onUpdateAttributes(attributes)` | Notifica o `StoryBookComponentController` para reconstruir o preview. |
| `multipleThemeSettings` | Opcional. Permite alternar temas diretamente pelo `storybook_ds` caso o projeto host não use um mixin próprio de tema. |
| `storybookTheme` / `toolPanelTheme` / `panelsConfig` | Opcionais. Customização visual do chrome do storybook. |

---

## Factories de `AttributeModel`

Use sempre o construtor mais específico para o tipo do parâmetro:

### 1. Texto editável realista (`AttributeModel.string`)
Preferível para rótulos, títulos, subtítulos, hints, mensagens de erro e
`semanticsLabel`. Aceita `description` (exibido como hint no campo):

```dart
AttributeModel.string(
  name: 'label',
  description: 'Texto curto exibido no componente.',
  selectedValue: 'Ativo',
  required: true, // ou canBeNull: true para opcionais
  builders: _buildersAll,
)
```

> Use `StorybookAttributeFactories.factoryAttributeModelString(...)` apenas
> quando quiser oferecer opções pré-prontas de Lorem Ipsum (5..120 palavras)
> para testar textos longos. Ele **não** aceita o parâmetro `description`.

### 2. Enum (`AttributeModel.enumType`)
Ideal para variantes semânticas, tamanhos, slots de ícone (`leading`/`trailing`)
e presets de estilo:

```dart
AttributeModel.enumType(
  name: 'variant',
  description: 'Variante semântica do componente.',
  selectedValue: MeuEnum.primary,
  values: MeuEnum.values,
  builders: _defaultOnly,
)
```

### 3. Booleano (`AttributeModel` padrão com `type: 'bool'`)
```dart
AttributeModel(
  name: 'enabled',
  type: 'bool',
  selectedValue: VariableOption(value: true),
  builders: _buildersAll,
)
```

### 4. Intervalo numérico (`rangeDoubleInterval` / `rangeIntInterval`)
```dart
AttributeModel.rangeDoubleInterval(
  name: 'elevation',
  begin: 0,
  end: 8,
  canBeNull: true,
  selectedValue: null,
  builders: _buildersAll,
)
```

### 5. Cor (`AttributeModel.color`)
```dart
AttributeModel.color(
  name: 'accentColor',
  canBeNull: true,
  selectedValue: null,
  variableOptions: const [Colors.indigo, Colors.teal, Colors.amber, Colors.red],
  builders: _buildersAll,
)
```

### 6. Callback (`AttributeModel` com `Function()?` ou `AttributeModel.function`)
- Para toggle simples de habilitado/nulo (ex.: `onTap`, `onPressed`):
  ```dart
  AttributeModel(
    name: 'onTap',
    type: 'Function()?',
    selectedValue: VariableOption(value: '(){}'),
    builders: _buildersAll,
  )
  ```
- Para disparar cenários de callback interativos no painel:
  ```dart
  AttributeModel.function(
    name: 'onSubmitted',
    function: (String value) { ... },
    scenarios: const [
      FunctionCallbackScenario(label: 'Valor válido', args: ['ok']),
    ],
    builders: _buildersAll,
  )
  ```

### 7. Objeto aninhado (`AttributeModel.objectInObject`)
Útil quando um parâmetro recebe um objeto de configuração com 2–4 campos simples
e função `merge`:

```dart
AttributeModel.objectInObject(
  name: 'settings',
  type: 'MySettings?',
  merge: (instance, fieldName, newValue) => ...,
  children: [...],
  selectedValue: VariableOption(value: const MySettings()),
  builders: _buildersAll,
)
```

---

## Regras de reatividade e atualização por Preset

Quando um botão de **Cenário pronto** em `extraAttributesConfigCustom` altera
múltiplos atributos de uma vez:

1. Atualize `selectedValue` preservando `textInDisplay` e
   `textInSelectedOptions` para enums:
   ```dart
   void _setAttribute(String name, dynamic value) {
     final attr = attributes.firstWhere((item) => item.name == name);
     if (value == null) {
       attr.selectedValue = VariableOption(value: null);
     } else if (value is Enum) {
       attr.selectedValue = VariableOption(
         value: value,
         textInDisplay: '$value',
         textInSelectedOptions: value.name,
       );
     } else {
       attr.selectedValue = VariableOption(value: value);
     }
   }
   ```
2. Notifique tanto o controller quanto o `State`:
   ```dart
   onUpdateAttributes(attributes);
   setState(() {});
   ```
3. Para o **contexto de apresentação** (que não faz parte do snippet de código),
   use `ValueNotifier<PresentationContext>` ouvido por `ValueListenableBuilder`
   dentro de `buildComponentWidget` — e libere em `dispose()`.

## Estilização de chips em `extraAttributesConfigCustom`

`CustomChipSelected` é interno ao pacote `storybook_ds`, mas
`StorybookThemeScope.of(context)` é exportado publicamente. Crie um widget
privado `_StoryOptionChip` lendo `StorybookThemeScope.of(context)`
(`chipSelectedBackgroundColor`, `chipUnselectedBackgroundColor`,
`chipSelectedTextColor`, `chipUnselectedTextColor`, `chipBorderRadius`,
`chipBorderColor`, `chipBorderWidth`) para manter consistência visual com o
painel lateral em qualquer tema.

---

## Template de Teste de Widget

Estrutura portátil recomendada para validar qualquer story criada com esta skill:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/storybook_ds.dart';

Future<List<FlutterErrorDetails>> _pumpStory(
  WidgetTester tester,
  Widget story, {
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final errors = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details);
  addTearDown(() => FlutterError.onError = originalOnError);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? ThemeData.light(useMaterial3: true),
      home: story,
    ),
  );
  await tester.pumpAndSettle();
  return errors;
}

void _setAttributeValue<T extends StatefulWidget>(
  Storybook<T> state,
  String name,
  dynamic value,
) {
  final attr = state.attributes.firstWhere((a) => a.name == name);
  attr.selectedValue = value == null ? null : VariableOption(value: value);
  // ignore: invalid_use_of_protected_member
  state.setState(() {});
}
```

> **Dica**: se precisar depurar uma falha ocultada por `FlutterError.onError`,
> verifique se alguma `expect(...)` falhou antes do `addTearDown` restaurar
> `FlutterError.onError` (ou inspecione `errors` antes das assertions).
