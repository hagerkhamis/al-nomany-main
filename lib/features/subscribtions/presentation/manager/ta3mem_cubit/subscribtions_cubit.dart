// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:gyms/features/subscribtions/data/models/my_messages_model/subscribtions.dart';
import 'package:gyms/features/subscribtions/domain/use_cases/subscribtions_use_case.dart';

part 'subscribtions_state.dart';

class SubscribtionsCubit extends Cubit<SubscribtionsState> {
  final SubscribtionsUseCase subscribtionsUseCase;
  String currentSubscriptionType = 'basic';
  
  SubscribtionsCubit(this.subscribtionsUseCase) : super(SubscribtionsInitial());

  Future<void> getAllSubscriptions({String type = 'basic'}) async {
    currentSubscriptionType = type;
    emit(const FetchLoading());
    
    try {
      final result = await subscribtionsUseCase.callAllSubscribtions(type: type);
      
      result.fold(
        (error) => emit(FetchFailed(error)),
        (subscriptions) {
          if (subscriptions == null || subscriptions.isEmpty) {
            emit(FetchSuccessful([], message: 'No $type subscriptions available'));
          } else {
            emit(FetchSuccessful(subscriptions));
          }
        },
      );
    } catch (e) {
      emit(FetchFailed('Failed to load $type subscriptions: $e'));
    }
  }
  
  // For backward compatibility
  Future<void> getAllMosalat() async {
    await getAllSubscriptions(type: 'basic');
  }
  
  // Filter subscriptions by type
  List<Subscribtions> filterSubscriptionsByType(List<Subscribtions> allSubscriptions, String type) {
    if (allSubscriptions.isEmpty) return [];
    
    // If the subscription already has a type set, filter by it
    if (allSubscriptions.any((sub) => sub.type != null)) {
      return allSubscriptions.where((sub) => sub.type == type).toList();
    }
    
    // Otherwise, apply default filtering logic
    switch (type) {
      case 'private':
        return allSubscriptions.where((sub) => 
          sub.title?.toLowerCase().contains('private') == true ||
          sub.title?.toLowerCase().contains('برايفت') == true
        ).toList();
        
      case 'locker':
        return allSubscriptions.where((sub) => 
          sub.title?.toLowerCase().contains('locker') == true ||
          sub.title?.toLowerCase().contains('لوكر') == true
        ).toList();
        
      case 'basic':
      default:
        return allSubscriptions.where((sub) => 
          !(sub.title?.toLowerCase().contains('private') == true ||
            sub.title?.toLowerCase().contains('برايفت') == true ||
            sub.title?.toLowerCase().contains('locker') == true ||
            sub.title?.toLowerCase().contains('لوكر') == true)
        ).toList();
    }
  }
}
