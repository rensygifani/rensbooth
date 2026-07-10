// lib/view/pages/pages.dart

library pages;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rensbooth/shared/shared.dart';
import 'package:rensbooth/model/model.dart';
import 'package:rensbooth/data/response/status.dart';
import 'package:rensbooth/viewmodel/frame_viewmodel.dart';
import 'package:rensbooth/viewmodel/camera_viewmodel.dart';
import 'package:rensbooth/viewmodel/session_viewmodel.dart';
import 'package:rensbooth/view/widgets/widgets.dart';

part 'splash_page.dart';
part 'onboarding_page.dart';
part 'home_page.dart';
part 'frame_picker_page.dart';
part 'custom_frame_page.dart';
part 'preview_page.dart';
part 'camera_page.dart';
part 'photo_preview_page.dart';
part 'result_page.dart';
part 'history_page.dart';
