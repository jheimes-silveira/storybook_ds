part of 'device_model.dart';

Future<dynamic> _openDeviceSizeAdjustDialog({
  required BuildContext context,
  required double initialValue,
  double min = 128,
  double max = 2688,
  String? title,
}) {
  return showDialog(
    context: context,
    builder: (context) => _DeviceSizeAdjustDialog(
      initialValue: initialValue,
      min: min,
      max: max,
      title: title,
    ),
  );
}

class _DeviceSizeAdjustDialog extends StatefulWidget {
  const _DeviceSizeAdjustDialog({
    required this.initialValue,
    required this.min,
    required this.max,
    this.title,
  });

  final double initialValue;
  final double min;
  final double max;
  final String? title;

  @override
  State<_DeviceSizeAdjustDialog> createState() =>
      _DeviceSizeAdjustDialogState();
}

class _DeviceSizeAdjustDialogState extends State<_DeviceSizeAdjustDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return AlertDialog(
      title: Text(widget.title ?? 'Input Value'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          autofocus: true,
          onSaved: (String? value) => navigator.pop(double.tryParse(value!)),
          keyboardType: TextInputType.number,
          validator: (value) {
            final parsedDouble = double.tryParse(value ?? '');
            if (parsedDouble == null) {
              return 'Please input only numbers';
            }
            final inBetweenMinMax =
                parsedDouble >= widget.min && parsedDouble <= widget.max;
            if (!inBetweenMinMax) {
              return 'Invalid range. (${widget.min} ~ ${widget.max})';
            }
            return null;
          },
          controller: _controller,
        ),
      ),
      actions: [
        TextButton(
          onPressed: navigator.pop,
          child: const Text('Close'),
        ),
        TextButton(
          child: const Text('Confirm'),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
            }
          },
        ),
      ],
    );
  }
}

/// Create a set of tiles to fine tune a custom device.
List<Widget> buildCustomDeviceTiles(BuildContext context) {
  final customDevice = context.select(
    (DevicePreviewStore store) => store.data.customDevice,
  );
  return [
    ToolPanelSection(
      title: 'Screen',
      children: [
        if (customDevice != null) ...[
          ListTile(
            title: const Text('Width'),
            trailing: GestureDetector(
              onTap: () {
                _openDeviceSizeAdjustDialog(
                  context: context,
                  initialValue: customDevice.screenSize.width,
                  title: 'Change Width',
                ).then((value) {
                  if (value == null) return;
                  // ignore: use_build_context_synchronously
                  final store = context.read<DevicePreviewStore>();
                  store.updateCustomDevice(
                    customDevice.copyWith(
                      screenSize: Size(value, customDevice.screenSize.height),
                    ),
                  );
                });
              },
              child: Text(customDevice.screenSize.width.toString()),
            ),
            subtitle: Slider(
              value: customDevice.screenSize.width,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    screenSize: Size(v, customDevice.screenSize.height),
                  ),
                );
              },
              min: 128,
              max: 2688,
              divisions: 20,
            ),
          ),
          ListTile(
            title: const Text('Height'),
            trailing: GestureDetector(
              child: Text(customDevice.screenSize.height.toString()),
              onTap: () {
                _openDeviceSizeAdjustDialog(
                  context: context,
                  initialValue: customDevice.screenSize.height,
                  title: 'Change Height',
                ).then((value) {
                  if (value == null) return;
                  // ignore: use_build_context_synchronously
                  final store = context.read<DevicePreviewStore>();
                  store.updateCustomDevice(
                    customDevice.copyWith(
                      screenSize: Size(customDevice.screenSize.width, value),
                    ),
                  );
                });
              },
            ),
            subtitle: Slider(
              value: customDevice.screenSize.height,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    screenSize: Size(customDevice.screenSize.width, v),
                  ),
                );
              },
              min: 128,
              max: 2688,
              divisions: 20,
            ),
          ),
          ListTile(
            title: const Text('Pixel ratio'),
            trailing: Text(customDevice.pixelRatio.toString()),
            subtitle: Slider(
              value: customDevice.pixelRatio,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    pixelRatio: v,
                  ),
                );
              },
              min: 1,
              max: 4,
              divisions: 3,
            ),
          ),
        ],
      ],
    ),
    ToolPanelSection(
      title: 'Safe areas',
      children: [
        if (customDevice != null) ...[
          ListTile(
            title: const Text('Left'),
            trailing: Text(customDevice.safeAreas.left.toString()),
            subtitle: Slider(
              value: customDevice.safeAreas.left,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    safeAreas: customDevice.safeAreas.copyWith(left: v),
                  ),
                );
              },
              min: 0,
              max: 128,
              divisions: 8,
            ),
          ),
          ListTile(
            title: const Text('Top'),
            trailing: Text(customDevice.safeAreas.top.toString()),
            subtitle: Slider(
              value: customDevice.safeAreas.top,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    safeAreas: customDevice.safeAreas.copyWith(top: v),
                  ),
                );
              },
              min: 0,
              max: 128,
              divisions: 8,
            ),
          ),
          ListTile(
            title: const Text('Right'),
            trailing: Text(customDevice.safeAreas.right.toString()),
            subtitle: Slider(
              value: customDevice.safeAreas.right,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    safeAreas: customDevice.safeAreas.copyWith(right: v),
                  ),
                );
              },
              min: 0,
              max: 128,
              divisions: 8,
            ),
          ),
          ListTile(
            title: const Text('Bottom'),
            trailing: Text(customDevice.safeAreas.bottom.toString()),
            subtitle: Slider(
              value: customDevice.safeAreas.bottom,
              onChanged: (v) {
                final store = context.read<DevicePreviewStore>();
                store.updateCustomDevice(
                  customDevice.copyWith(
                    safeAreas: customDevice.safeAreas.copyWith(bottom: v),
                  ),
                );
              },
              min: 0,
              max: 128,
              divisions: 8,
            ),
          ),
        ],
      ],
    ),
    ToolPanelSection(
      title: 'System',
      children: [
        ..._allPlatforms.map(
          (p) => ListTile(
            leading: TargetPlatformIcon(platform: p),
            title: Text(
              p.name,
            ),
            onTap: () {
              final store = context.read<DevicePreviewStore>();
              if (customDevice != null) {
                store.updateCustomDevice(
                  customDevice.copyWith(
                    platform: p,
                  ),
                );
              }
            },
          ),
        ),
      ],
    ),
    ToolPanelSection(
      title: 'Form factor',
      children: [
        ..._allDeviceTypes.map(
          (type) => ListTile(
            leading: DeviceTypeIcon(
              type: type,
            ),
            title: Text(
              type.name,
            ),
            onTap: () {
              final store = context.read<DevicePreviewStore>();
              if (customDevice != null) {
                store.updateCustomDevice(
                  customDevice.copyWith(
                    type: type,
                  ),
                );
              }
            },
          ),
        ),
      ],
    ),
  ];
}
