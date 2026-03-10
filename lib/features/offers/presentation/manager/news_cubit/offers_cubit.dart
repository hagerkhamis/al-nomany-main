// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/my_messages_model/offers.dart';
import '../../../domain/use_cases/offers_use_case.dart';

part 'offers_state.dart';

class OffersCubit extends Cubit<OffersState> {
  OffersUseCase newsUseCase;
  OffersCubit(this.newsUseCase) : super(NewsInitial()) {
    debugPrint('🔵 OffersCubit created');
  }

  Future<void> getAllOffers(String userId) async {
    debugPrint('🔵 OffersCubit.getAllOffers called with userId: $userId');
    emit(const FetchLoading());
    debugPrint('🔵 OffersCubit - Emitted FetchLoading');
    final result = await newsUseCase.callAllOffers(userId);
    debugPrint('🔵 OffersCubit - UseCase result received: ${result.isRight() ? "Success" : "Error"}');

    emit(result.fold(FetchFailed.new, FetchSuccessful.new));
    debugPrint('🔵 OffersCubit - Emitted final state');
  }
}
