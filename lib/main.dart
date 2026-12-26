export 'app/counsel_app.dart' show CounselApp;
export 'features/matters/presentation/matter_detail_page.dart'
    show MatterDetailPage;
export 'features/matters/presentation/matters_page.dart' show MattersPage;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import 'app/counsel_app.dart';

void main() => runApp(const ProviderScope(child: CounselApp()));
