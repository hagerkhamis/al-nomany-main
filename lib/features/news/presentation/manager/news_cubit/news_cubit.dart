// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/news.dart';
import '../../../domain/use_cases/news_use_case.dart';

part 'news_state.dart';

class NewsCubit extends Cubit<NewsState> {
  NewsUseCase newsUseCase;
  NewsCubit(this.newsUseCase) : super(NewsInitial()) {
    debugPrint('🔵 NewsCubit created');
  }

  Future<void> getAllNews(String userId) async {
    debugPrint('🔵 NewsCubit.getAllNews called with userId: $userId');
    if (isClosed) {
      debugPrint('⚠️ NewsCubit is closed, returning');
      return;
    }
    emit(const FetchLoading());
    debugPrint('🔵 NewsCubit - Emitted FetchLoading');
    final result = await newsUseCase.callAllNews(userId);
    debugPrint('🔵 NewsCubit - UseCase result received: ${result.isRight() ? "Success" : "Error"}');

    if (!isClosed) {
      emit(result.fold(FetchFailed.new, FetchSuccessful.new));
      debugPrint('🔵 NewsCubit - Emitted final state');
    } else {
      debugPrint('⚠️ NewsCubit is closed, not emitting');
    }
  }
}
