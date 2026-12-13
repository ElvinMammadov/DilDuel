library quiz;

import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dic/core/analytics/analytics_service.dart';
import 'package:flutter_dic/core/components/app_back_bar.dart';
import 'package:flutter_dic/core/components/app_bottom_sheet.dart';
import 'package:flutter_dic/core/components/app_card.dart';
import 'package:flutter_dic/core/components/app_dialog.dart';
import 'package:flutter_dic/core/components/app_drag_handle.dart';
import 'package:flutter_dic/core/components/app_icon_filled_card.dart';
import 'package:flutter_dic/core/components/app_filled_card_list.dart';
import 'package:flutter_dic/core/components/app_loading_view.dart';
import 'package:flutter_dic/core/components/app_pill.dart';
import 'package:flutter_dic/core/components/app_segmented_control.dart';
import 'package:flutter_dic/core/components/app_sheet_surface.dart';
import 'package:flutter_dic/core/components/buttons/app_elevated_button.dart';
import 'package:flutter_dic/core/data/models/answer_record.dart';
import 'package:flutter_dic/core/data/repositories/listening_result_repository.dart';
import 'package:flutter_dic/core/data/repositories/quiz_result_repository.dart';
import 'package:flutter_dic/core/error/failures.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_dic/core/state/ads_cubit.dart';
import 'package:flutter_dic/core/state/app_cubit.dart';
import 'package:flutter_dic/core/state/app_state.dart';
import 'package:flutter_dic/core/theme/app_colors.dart';
import 'package:flutter_dic/core/theme/app_text_styles.dart';
import 'package:flutter_dic/core/utils/dimensions.dart';
import 'package:flutter_dic/features/shared/widgets/answer_options.dart';
import 'package:flutter_dic/features/shared/widgets/result_animation.dart';
import 'package:flutter_dic/features/auth/auth.dart';
import 'package:flutter_dic/features/quiz/domain/entities/quiz_word.dart';
import 'package:flutter_dic/features/quiz/domain/models/quiz_result.dart';
import 'package:flutter_dic/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:flutter_dic/features/listening/listening.dart';
import 'package:injectable/injectable.dart';
import 'package:dartz/dartz.dart' as dartz;

// Bloc
part 'presentation/bloc/quiz_bloc.dart';
part 'presentation/bloc/quiz_state.dart';

// Widgets
part 'presentation/widgets/quiz/quiz_content.dart';
part 'presentation/widgets/quiz/quiz_error_view.dart';
part 'presentation/widgets/quiz/quiz_initial_view.dart';
part 'presentation/widgets/quiz/quiz_in_progress_view.dart';
part 'presentation/widgets/quiz/quiz_question.dart';
part 'presentation/widgets/quiz/quiz_result_view.dart';
part 'presentation/widgets/results/results_tab.dart';

// Dialogs
part 'presentation/widgets/quiz/quiz_restart_dialog.dart';
part 'presentation/widgets/quiz/quiz_cancel_dialog.dart';

// Screens
part 'presentation/screens/quiz_screen.dart';
