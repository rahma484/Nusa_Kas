import 'package:flutter/material.dart';

import 'ui/core/app_theme.dart';
import 'ui/kas/home_screen.dart';
import 'ui/kas/kas_view_model.dart';

void main() => runApp(const NusaKasApp());

class NusaKasApp extends StatefulWidget {
  const NusaKasApp({super.key, this.viewModel});

  /// Opsional: view model dari luar (berguna untuk test).
  final KasViewModel? viewModel;

  @override
  State<NusaKasApp> createState() => _NusaKasAppState();
}

class _NusaKasAppState extends State<NusaKasApp> {
  late final KasViewModel _viewModel;
  late final bool _milikSendiri;

  @override
  void initState() {
    super.initState();
    _milikSendiri = widget.viewModel == null;
    _viewModel = widget.viewModel ?? KasViewModel();
  }

  @override
  void dispose() {
    if (_milikSendiri) _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaKas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeScreen(viewModel: _viewModel),
    );
  }
}
