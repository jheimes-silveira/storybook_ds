import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/locales/locales.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/widgets/search_field.dart';

import '../../../../state/store.dart';

/// A page for picking a simulated locale.
class LocalePicker extends StatefulWidget {
  /// Create a new page for picking a simulated locale.
  const LocalePicker({
    super.key,
  });

  @override
  LocalePickerState createState() => LocalePickerState();
}

class LocalePickerState extends State<LocalePicker> {
  String filter = '';
  List<NamedLocale>? _cachedLocales;
  String? _cachedFilter;
  List<NamedLocale> _filteredLocales = const [];

  @override
  Widget build(BuildContext context) {
    final locales = context.select(
      (DevicePreviewStore store) => store.locales,
    );
    final selectedLocale = context.select(
      (DevicePreviewStore store) => store.data.locale,
    );

    final normalizedFilter = filter.trim().toLowerCase();
    if (!identical(_cachedLocales, locales) ||
        _cachedFilter != normalizedFilter) {
      _cachedLocales = locales;
      _cachedFilter = normalizedFilter;
      _filteredLocales = normalizedFilter.isEmpty
          ? locales
          : locales
              .where(
                (locale) =>
                    locale.name.toLowerCase().contains(normalizedFilter) ||
                    locale.code.toLowerCase().contains(normalizedFilter),
              )
              .toList(growable: false);
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Locale'),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 10.0),
        child: Column(
          children: [
            ToolbarSearchField(
              hintText: 'Search by locale name or code',
              text: filter,
              onTextChanged: (value) => setState(() => filter = value),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredLocales.length,
                itemExtent: 64,
                itemBuilder: (context, index) {
                  final locale = _filteredLocales[index];
                  final isSelected = locale.code == selectedLocale;
                  return ListTile(
                    onTap: !isSelected
                        ? () {
                            final store = context.read<DevicePreviewStore>();
                            store.data =
                                store.data.copyWith(locale: locale.code);
                            Navigator.pop(context);
                          }
                        : null,
                    title: Text(
                      locale.name,
                    ),
                    subtitle: Text(
                      locale.code,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
